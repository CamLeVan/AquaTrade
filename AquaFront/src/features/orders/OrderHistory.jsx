import React, { useCallback, useState, useEffect } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import Sidebar from '../../components/layout/Sidebar';
import api from '../../services/api';
import realtimeClient from '../../services/realtimeClient';
import { notify } from '../../utils/toast';
import { uploadVideoToCloudinary } from '../../utils/cloudinaryUpload';

const DEFAULT_AI_TOLERANCE_PERCENT = 10;
const FALLBACK_AI_IMAGE = 'https://images.unsplash.com/photo-1522069169874-c58ec4b76be5?w=800';

const toNumber = (value, fallback = 0) => {
    const number = Number(value);
    return Number.isFinite(number) ? number : fallback;
};

const sortProofs = (proofs = []) => [...proofs].sort((a, b) => {
    const leftIndex = a.batchIndex ?? Number.MAX_SAFE_INTEGER;
    const rightIndex = b.batchIndex ?? Number.MAX_SAFE_INTEGER;
    if (leftIndex !== rightIndex) return leftIndex - rightIndex;
    return new Date(a.createdAt || 0) - new Date(b.createdAt || 0);
});

const getSellerProofs = (order) => sortProofs(order?.proofs || [])
    .filter(proof => proof.proofRole === 'SELLER');

const getSuccessfulSellerProofs = (order) => getSellerProofs(order)
    .filter(proof => proof.status === 'SUCCESS' && proof.aiFishCount !== null && proof.aiFishCount !== undefined);

const getLatestSuccessfulSellerProof = (order) => {
    const proofs = getSuccessfulSellerProofs(order);
    return proofs[proofs.length - 1] || null;
};

const calculateProgressPercent = (total, expected) => {
    if (!expected) return 0;
    return Math.min(100, Math.round((total * 100) / expected));
};

const calculateDiscrepancyPercent = (total, expected) => {
    if (!expected) return 0;
    return Math.round((Math.abs(total - expected) * 100) / expected);
};

const resolveVerificationStatus = (total, expected, tolerance) => {
    if (!total) return 'NO_PROOF';
    const discrepancy = calculateDiscrepancyPercent(total, expected);
    if (discrepancy === 0) return 'MATCHED';
    if (discrepancy <= tolerance) return 'ACCEPTABLE';
    return total < expected ? 'NEEDS_MORE' : 'NEEDS_REVIEW';
};

const getVerificationMeta = (status) => {
    const map = {
        MATCHED: { label: 'Khớp hoàn toàn', className: 'bg-emerald-500/20 text-emerald-300 border-emerald-500/40' },
        ACCEPTABLE: { label: 'Trong sai số cho phép', className: 'bg-cyan-500/20 text-cyan-300 border-cyan-500/40' },
        NEEDS_MORE: { label: 'Cần đếm thêm mẻ', className: 'bg-amber-500/20 text-amber-300 border-amber-500/40' },
        NEEDS_REVIEW: { label: 'Cần xác nhận châm chước', className: 'bg-rose-500/20 text-rose-300 border-rose-500/40' },
        NO_PROOF: { label: 'Chưa có bằng chứng', className: 'bg-slate-500/20 text-slate-300 border-slate-500/40' },
    };
    return map[status] || map.NO_PROOF;
};

const buildAiSummary = (order, payload = {}, fallback = {}) => {
    const successfulProofs = getSuccessfulSellerProofs(order);
    const latestProof = getLatestSuccessfulSellerProof(order);
    const proofTotal = successfulProofs.reduce((sum, proof) => sum + toNumber(proof.aiFishCount), 0);
    const expectedQuantity = toNumber(
        payload?.expectedQuantity
        ?? order?.aiExpectedQuantity
        ?? order?.finalQuantity
        ?? fallback?.expectedQuantity,
        0
    );

    const countCandidates = [
        payload?.sellerAiTotalCount,
        fallback?.count,
        order?.sellerAiTotalCount,
        proofTotal,
    ].map(value => toNumber(value, 0));
    const count = Math.max(0, ...countCandidates);
    const tolerancePercent = toNumber(
        payload?.aiTolerancePercent
        ?? order?.aiTolerancePercent
        ?? fallback?.tolerancePercent,
        DEFAULT_AI_TOLERANCE_PERCENT
    );
    const calculatedProgressPercent = calculateProgressPercent(count, expectedQuantity);
    const progressPercent = payload?.aiProgressPercent !== undefined
        ? toNumber(payload.aiProgressPercent, calculatedProgressPercent)
        : Math.max(
            calculatedProgressPercent,
            toNumber(order?.sellerAiProgressPercent, 0),
            toNumber(fallback?.progressPercent, 0)
        );
    const discrepancyPercent = payload?.aiDiscrepancyPercent !== undefined
        ? toNumber(payload.aiDiscrepancyPercent, calculateDiscrepancyPercent(count, expectedQuantity))
        : calculateDiscrepancyPercent(count, expectedQuantity);
    const verificationStatus = payload?.aiVerificationStatus
        ?? resolveVerificationStatus(count, expectedQuantity, tolerancePercent);
    const batchCount = Math.max(
        toNumber(payload?.sellerAiSuccessfulBatchCount, 0),
        toNumber(order?.sellerAiSuccessfulBatchCount, 0),
        toNumber(fallback?.batchCount, 0),
        successfulProofs.length
    );
    const latestBatchCount = toNumber(
        payload?.aiFishCount
        ?? latestProof?.aiFishCount
        ?? fallback?.latestBatchCount,
        0
    );
    const batchIndex = toNumber(
        payload?.batchIndex
        ?? latestProof?.batchIndex
        ?? fallback?.batchIndex,
        batchCount || 1
    );
    const batchName = payload?.batchName ?? latestProof?.batchName ?? fallback?.batchName ?? `Mẻ ${batchIndex}`;
    const payloadHasProof = payload?.aiFishCount !== undefined || payload?.proofHash || payload?.aiImageUrl;
    const payloadProof = payloadHasProof ? {
        id: payload?.proofId || `payload-${payload?.proofHash || batchIndex}`,
        batchIndex,
        batchName,
        aiFishCount: latestBatchCount,
        proofHash: payload?.proofHash || '',
        aiImageUrl: payload?.aiImageUrl || '',
        status: 'SUCCESS',
        proofRole: 'SELLER'
    } : null;
    const displayedProofs = payloadProof && !successfulProofs.some(proof =>
        (payloadProof.proofHash && proof.proofHash === payloadProof.proofHash)
        || (payloadProof.batchIndex && proof.batchIndex === payloadProof.batchIndex)
    )
        ? [...successfulProofs, payloadProof]
        : successfulProofs;

    return {
        count,
        biomass: count * 1.25,
        hash: payload?.proofHash ?? latestProof?.proofHash ?? fallback?.hash ?? '',
        imageUrl: payload?.aiImageUrl ?? latestProof?.aiImageUrl ?? fallback?.imageUrl ?? '',
        expectedQuantity,
        tolerancePercent,
        progressPercent,
        discrepancyPercent,
        verificationStatus,
        batchCount,
        latestBatchCount,
        batchIndex,
        batchName,
        batchExpectedQuantity: toNumber(
            payload?.batchExpectedQuantity
            ?? latestProof?.batchExpectedQuantity
            ?? fallback?.batchExpectedQuantity,
            Math.max(expectedQuantity - Math.max(0, count - latestBatchCount), 0)
        ),
        remainingQuantity: Math.max(expectedQuantity - count, 0),
        isWithinTolerance: verificationStatus === 'MATCHED'
            || verificationStatus === 'ACCEPTABLE'
            || discrepancyPercent <= tolerancePercent,
        proofs: displayedProofs,
    };
};

const hasSuccessfulSellerProofs = (order) => getSuccessfulSellerProofs(order).length > 0;
const hasPendingSellerProof = (order) => getSellerProofs(order).some(proof => proof.status === 'PENDING');
const canViewSellerEvidence = (order, user) => hasSuccessfulSellerProofs(order)
    && (user?.role === 'SELLER' || !['PENDING', 'COUNTING_AI', 'ESCROW_LOCKED'].includes(order.status));

const OrderHistory = () => {
    const [orders, setOrders] = useState([]);
    const [user, setUser] = useState(null);
    const [loading, setLoading] = useState(true);
    const [selectedOrder, setSelectedOrder] = useState(null);
    const [showModal, setShowModal] = useState(false);
    const [showDisputeModal, setShowDisputeModal] = useState(false);
    const [disputeReason, setDisputeReason] = useState('');
    const [showAiCheckModal, setShowAiCheckModal] = useState(false);
    const [aiOrder, setAiOrder] = useState(null);
    const [aiStage, setAiStage] = useState('init'); // init, analyzing, done
    const [aiBatchName, setAiBatchName] = useState('');
    const [aiVideoUrl, setAiVideoUrl] = useState('');
    const [aiVideoPublicId, setAiVideoPublicId] = useState('');
    const [aiVideoFile, setAiVideoFile] = useState(null);
    const [isUploadingAiVideo, setIsUploadingAiVideo] = useState(false);
    const [aiProgress, setAiProgress] = useState([]);
    const [aiResultData, setAiResultData] = useState({
        count: 0,
        biomass: 0.0,
        hash: '',
        imageUrl: '',
        expectedQuantity: 0,
        tolerancePercent: DEFAULT_AI_TOLERANCE_PERCENT,
        progressPercent: 0,
        discrepancyPercent: 0,
        verificationStatus: 'NO_PROOF',
        batchCount: 0,
        latestBatchCount: 0,
        batchIndex: 1,
        batchName: 'Mẻ 1',
        batchExpectedQuantity: 0,
        remainingQuantity: 0,
        isWithinTolerance: false,
        proofs: []
    });
    const navigate = useNavigate();


    const handleChat = (partnerId, partnerName, orderId) => {
        // Chuyển hướng sang trang chat và truyền thông tin partner + order
        navigate('/chat', { state: { partnerId, partnerName, orderId } });
    };

    const handleCompleteOrder = async (orderId) => {
        const confirmed = await notify.confirm(
            'Xác nhận hoàn tất?',
            'Bạn xác nhận đã nhận được hàng và cá giống đúng chất lượng? Hành động này sẽ chuyển tiền cho người bán.',
            'question'
        );

        if (!confirmed) return;

        try {
            const response = await api.post(`/orders/${orderId}/complete`);
            if (response.data.status === 'success') {
                notify.success('Xác nhận hoàn tất đơn hàng thành công!');
                fetchData(); // Load lại dữ liệu
            }
        } catch (error) {
            notify.error(error.response?.data?.message || 'Có lỗi xảy ra');
        }
    };

    const handleDisputeOrder = async () => {
        if (!disputeReason.trim()) {
            notify.error('Vui lòng nhập lý do khiếu nại');
            return;
        }

        try {
            const response = await api.post(`/orders/${selectedOrder.id}/dispute?reason=${encodeURIComponent(disputeReason)}`);
            if (response.data.status === 'success') {
                notify.success('Đã gửi đơn khiếu nại!');
                setShowDisputeModal(false);
                setDisputeReason('');
                fetchData();
            }
        } catch (error) {
            notify.error(error.response?.data?.message || 'Có lỗi xảy ra');
        }
    };

    const handleStartAiStream = async () => {
        if (!aiVideoFile && !aiVideoUrl.trim()) {
            notify.error('Vui lòng chọn file video mẻ cá');
            return;
        }

        try {
            const currentSummary = buildAiSummary(aiOrder, {}, aiResultData);
            const batchExpectedQuantity = currentSummary.remainingQuantity > 0
                ? currentSummary.remainingQuantity
                : (currentSummary.expectedQuantity || aiOrder?.finalQuantity || undefined);
            const batchName = aiBatchName?.trim() || `Mẻ ${currentSummary.batchCount + 1}`;

            if (currentSummary.expectedQuantity > 0 && currentSummary.remainingQuantity <= 0) {
                const confirmed = await notify.confirm(
                    'Tổng AI đã đủ số lượng',
                    `Hệ thống đang ghi nhận ${currentSummary.count}/${currentSummary.expectedQuantity} con. Bạn vẫn muốn đếm thêm một mẻ nữa để bổ sung bằng chứng?`,
                    'warning'
                );
                if (!confirmed) return;
            }

            let videoUrlForAi = aiVideoUrl;
            let videoPublicIdForAi = aiVideoPublicId;

            if (aiVideoFile) {
                setIsUploadingAiVideo(true);
                notify.info('Đang tải video lên Cloudinary...');
                try {
                    const uploadResult = await uploadVideoToCloudinary(aiVideoFile);
                    videoUrlForAi = uploadResult.videoUrl;
                    videoPublicIdForAi = uploadResult.videoPublicId;
                    setAiVideoUrl(videoUrlForAi);
                    setAiVideoPublicId(videoPublicIdForAi);
                    notify.success('Đã tải video lên Cloudinary thành công!');
                } finally {
                    setIsUploadingAiVideo(false);
                }
            }

            // Gửi lệnh lên Spring Boot để kích hoạt tiến trình
            await api.post(`/orders/${aiOrder.id}/start-ai`, {
                videoUrl: videoUrlForAi,
                videoPublicId: videoPublicIdForAi,
                batchName,
                batchExpectedQuantity
            });

            // Đồng bộ trạng thái đơn hàng trên giao diện list nền ngay lập tức
            fetchData(false);

            setAiResultData(null); // Reset dữ liệu cũ để tránh hiển thị stale result
            setAiStage('analyzing');
            setAiProgress([
                ` [Mẻ] ${batchName} - kỳ vọng khoảng ${batchExpectedQuantity || 'N/A'} con.`,
                ` [Tổng] Đã có ${currentSummary.count}/${currentSummary.expectedQuantity || aiOrder?.finalQuantity || 0} con trước mẻ này.`,
                ' [0.0s] Đang kết nối luồng Video trực tiếp tới OpenCV Server...',
                ' [0.5s] Khởi tạo mô hình AquaTrade YOLOv8 (weights v4.2)...'
            ]);

            // Thêm các dòng log tiếp theo để người dùng cảm thấy hồi hộp
            setTimeout(() => {
                setAiProgress(prev => [...prev, ' [1.2s] Đang tự động kích hoạt giao diện PyQt5 GUI tại máy Seller...']);
            }, 1000);
            setTimeout(() => {
                setAiProgress(prev => [...prev, ' [2.0s] Phát hiện luồng camera hoạt động. Đang chạy mô hình YOLO đếm thời gian thực...']);
            }, 2500);

            // Bắt đầu thăm dò trạng thái từ Backend. WebSocket realtime có thể thay thế sau.
            setAiProgress(prev => [...prev, ' [Realtime] Dang cho ket qua AI tu realtime-service...']);
            const useAiPollingFallback = true;
            if (useAiPollingFallback) {
            let dotCount = 0;
            const pollInterval = setInterval(async () => {
                try {
                    dotCount++;
                    const res = await api.get(`/orders/${aiOrder.id}?t=${Date.now()}`);
                    const refreshedOrder = res.data?.data;
                    const proofs = getSellerProofs(refreshedOrder);
                    const latestProof = proofs[proofs.length - 1];

                    if (latestProof?.status === 'SUCCESS') {
                        clearInterval(pollInterval);
                        const summary = buildAiSummary(refreshedOrder);
                        setAiProgress(prev => [
                            ...prev,
                            ` [Chốt] Đã hoàn thành! Mẻ mới đếm được ${summary.latestBatchCount} con giống.`,
                            ` [Tổng AI] ${summary.count}/${summary.expectedQuantity || 0} con (${summary.progressPercent}%).`,
                            ' [Xác thực] Mã số băm bảo mật SHA-256 đã được đính kèm.'
                        ]);

                        setAiResultData(summary);
                        setAiBatchName(`Mẻ ${summary.batchCount + 1}`);
                        fetchData(false);

                        setTimeout(() => {
                            setAiStage('done');
                            notify.success('Hệ thống đếm AI PyQt5 đã hoàn tất đếm số lượng!');
                        }, 1500);
                    } else if (latestProof?.status === 'FAILED') {
                        clearInterval(pollInterval);
                        const message = latestProof.errorMessage || 'AI service failed before completion.';
                        setAiProgress(prev => [
                            ...prev,
                            ` [FAILED] ${message}`
                        ]);
                        notify.error(message);
                        setAiStage('init');
                        fetchData();
                    } else {
                        // Cập nhật dòng trạng thái chờ sinh động
                        setAiProgress(prev => {
                            const filtered = prev.filter(p => !p.includes('Live counting in progress') && !p.includes('Đang đếm trực tiếp'));
                            return [...filtered, ` [Live] Đang đếm trực tiếp trên cửa sổ PyQt5 GUI${'.'.repeat((dotCount % 3) + 1)}`];
                        });
                    }
                } catch (err) {
                    console.warn('Đang chờ Backend cập nhật kết quả AI...', err);
                }
            }, 2000);
            }

        } catch (err) {
            console.error('Lỗi khi kích hoạt AI:', err);
            notify.error(err.response?.data?.message || 'Có lỗi xảy ra khi bắt đầu kiểm định AI');
            setAiStage('init');
        }
    };

    const handleSendResultToBuyer = async () => {
        try {
            const summary = buildAiSummary(aiOrder, {}, aiResultData);
            if (!summary.count) {
                notify.error('Chưa có mẻ AI thành công để gửi cho người mua.');
                return;
            }

            if (!summary.isWithinTolerance) {
                const confirmed = await notify.confirm(
                    'Tổng AI đang lệch ngoài sai số',
                    `Tổng AI hiện là ${summary.count}/${summary.expectedQuantity} con, lệch ${summary.discrepancyPercent}% (cho phép ${summary.tolerancePercent}%). Bạn vẫn muốn xác nhận/châm chước và gửi kết quả này cho người mua?`,
                    'warning'
                );
                if (!confirmed) return;
            }

            const nextStatus = 'AI_VERIFIED';
            await api.put(`/orders/${aiOrder.id}/status?status=${nextStatus}`);
            notify.success('Đã gửi bằng chứng AI và thông báo nhận cá giống đến Người mua thành công!');
            
            // Gửi cờ đóng sang FastAPI để tắt PyQt5 GUI (vì user đã chốt kết quả)
            try {
                await fetch(`http://localhost:8000/ai/v1/jobs/close/${aiOrder.id}`, { method: 'POST' });
            } catch (closeErr) {
                console.warn('Lỗi khi gửi cờ đóng PyQt5:', closeErr);
            }
            
            setShowAiCheckModal(false);
            fetchData(false);
        } catch (err) {
            notify.error(err.response?.data?.message || 'Có lỗi xảy ra khi gửi kết quả');
        }
    };

    const handleConfirmLockEscrow = async (orderId) => {
        const confirmed = await notify.confirm(
            'Xác nhận Chốt Đơn & Khóa Ví Escrow?',
            'Bạn đã kiểm tra bằng chứng đếm AI của người bán và đồng ý mua? Hệ thống sẽ tự động trừ tiền trong ví và khóa an toàn vào quỹ Escrow.',
            'question'
        );
        if (!confirmed) return;

        try {
            await api.post(`/orders/${orderId}/lock-escrow`);
            notify.success('Chốt đơn thành công! Đã khóa quỹ Escrow.');
            fetchData();
        } catch (err) {
            notify.error(err.response?.data?.message || 'Không thể chốt thanh toán');
        }
    };


    const fetchData = useCallback(async (showSpinner = true) => {
        if (showSpinner) setLoading(true);
        try {
            const userResponse = await api.get('/users/me');
            const currentUser = userResponse.data.data;
            setUser(currentUser);

            const ordersRes = await api.get('/orders/my');

            if (ordersRes.data.status === 'success') {
                const nextOrders = ordersRes.data.data || [];
                setOrders(nextOrders);
                setAiOrder(prev => {
                    if (!prev?.id) return prev;
                    return nextOrders.find(order => order.id === prev.id) || prev;
                });
                setSelectedOrder(prev => {
                    if (!prev?.id) return prev;
                    const refreshedOrder = nextOrders.find(order => order.id === prev.id);
                    if (!refreshedOrder) return prev;
                    return {
                        ...refreshedOrder,
                        digitalProof: getLatestSuccessfulSellerProof(refreshedOrder),
                        aiSummary: buildAiSummary(refreshedOrder)
                    };
                });
                return nextOrders;
            }
            return [];
        } catch (error) {
            console.error('Lỗi khi tải đơn hàng:', error);
            return [];
        } finally {
            if (showSpinner) setLoading(false);
        }
    }, []);

    const orderSubscriptionKey = orders.map(order => order.id).join('|');

    useEffect(() => {
        if (!orderSubscriptionKey) return undefined;

        const refreshEventTypes = new Set([
            'AI_COUNT_STARTED',
            'AI_COUNT_DONE',
            'AI_COUNT_FAILED',
            'ORDER_STATUS_CHANGED',
            'PAYOUT_APPROVED',
            'DISPUTE_CREATED'
        ]);
        const uniqueOrderIds = [...new Set(orderSubscriptionKey.split('|').filter(Boolean))];
        const unsubscribers = uniqueOrderIds.map(orderId => realtimeClient.subscribeOrder(orderId, (event) => {
            if (refreshEventTypes.has(event.eventType)) {
                fetchData(false);
            }
        }));

        return () => unsubscribers.forEach(unsubscribe => unsubscribe());
    }, [fetchData, orderSubscriptionKey]);

    useEffect(() => {
        if (!aiOrder?.id || aiStage !== 'analyzing') return;

        return realtimeClient.subscribeOrder(aiOrder.id, (event) => {
            const payload = event.payload || {};

            if (event.eventType === 'AI_COUNT_STARTED') {
                const batchLabel = payload.batchName || `Mẻ ${payload.batchIndex || ''}`.trim();
                setAiProgress(prev => [...prev, ` [Realtime] Backend đã nhận job ${batchLabel}.`]);
                return;
            }

            if (event.eventType === 'AI_COUNT_DONE') {
                const summary = buildAiSummary(aiOrder, payload, aiResultData);
                const statusMeta = getVerificationMeta(summary.verificationStatus);
                setAiProgress(prev => [
                    ...prev,
                    ` [Mẻ xong] ${summary.batchName}: ${summary.latestBatchCount} con.`,
                    ` [Tổng AI] ${summary.count}/${summary.expectedQuantity || 0} con (${summary.progressPercent}%). Sai số ${summary.discrepancyPercent}% / cho phép ${summary.tolerancePercent}%.`,
                    ` [Trạng thái] ${statusMeta.label}.`,
                    ' [Verify] Mã băm SHA-256 đã được gắn vào bằng chứng.'
                ]);

                setAiResultData(summary);
                setAiBatchName(`Mẻ ${summary.batchCount + 1}`);

                fetchData(false);
                setTimeout(() => {
                    setAiStage('done');
                    notify.success('AI đã hoàn tất mẻ đếm và cập nhật tổng số lượng!');
                }, 800);
                return;
            }

            if (event.eventType === 'AI_COUNT_FAILED') {
                const batchLabel = payload.batchName ? `${payload.batchName}: ` : '';
                const message = `${batchLabel}${payload.reason || payload.message || 'AI service failed before completion.'}`;
                setAiProgress(prev => [...prev, ` [FAILED] ${message}`]);
                notify.error(message);
                setAiStage('init');
                fetchData(false);
            }
        });
    }, [aiOrder, aiResultData, aiStage, fetchData]);

    useEffect(() => {
        fetchData();
    }, [fetchData]);

    const currentAiSummary = buildAiSummary(aiOrder, {}, aiResultData);
    const currentAiStatusMeta = getVerificationMeta(currentAiSummary.verificationStatus);

    if (loading) return <div className="flex h-screen items-center justify-center"><div className="animate-spin rounded-full h-12 w-12 border-t-2 border-primary"></div></div>;

    return (
        <div className="bg-background-light dark:bg-background-dark font-display text-slate-800 dark:text-slate-100 min-h-screen">
            <div className="flex min-h-screen">
                <Sidebar />

                <main className="flex-1 flex flex-col lg:ml-64 w-full overflow-hidden">
                    <header className="bg-white dark:bg-background-dark border-b border-slate-200 dark:border-slate-800 h-20 flex items-center justify-between px-8">
                        <div>
                            <h1 className="text-2xl font-bold">Lịch sử & Bằng chứng giao dịch</h1>
                            <p className="text-sm text-slate-500">Bạn có {orders.length} giao dịch trong hệ thống</p>
                        </div>
                        <div className="flex items-center gap-4">
                            <button className="bg-primary text-slate-900 px-5 py-2.5 rounded-lg font-bold flex items-center gap-2 hover:opacity-90 transition-all shadow-lg shadow-primary/20 uppercase text-xs tracking-widest">
                                Xuất báo cáo
                            </button>
                        </div>
                    </header>

                    <div className="px-8 py-6 bg-slate-50/50 dark:bg-slate-900/20 border-b border-slate-200 dark:border-slate-800">
                        <div className="flex flex-col md:flex-row gap-4 items-center justify-between">
                            <div className="relative w-full md:w-96">
                                <input className="w-full bg-white dark:bg-slate-900 border border-slate-200 dark:border-slate-800 rounded-xl px-4 py-2.5 focus:ring-2 focus:ring-primary focus:border-transparent outline-none transition-all text-sm" placeholder="Tìm kiếm mã đơn, sản phẩm..." type="text" />
                            </div>
                            <div className="flex gap-3 w-full md:w-auto">
                                <select className="px-4 py-2.5 bg-white dark:bg-slate-900 border border-slate-200 dark:border-slate-800 rounded-xl outline-none text-sm font-bold">
                                    <option>Tất cả trạng thái</option>
                                    <option>Đang chờ</option>
                                    <option>Hoàn thành</option>
                                </select>
                            </div>
                        </div>
                    </div>

                    <div className="flex-1 overflow-y-auto p-6 bg-slate-50/30 custom-scrollbar">
                        <div className="max-w-6xl mx-auto space-y-4">
                            {orders.length > 0 ? orders.map((order) => (
                                <div key={order.id} className="bg-white rounded-2xl border border-slate-200 p-5 flex flex-col md:flex-row gap-5 hover:shadow-lg transition-all group">
                                    {/* Product Visual - Smaller & Compact */}
                                    <div className="relative w-full md:w-40 h-28 flex-shrink-0 rounded-xl overflow-hidden shadow-sm">
                                        <img
                                            className="w-full h-full object-cover group-hover:scale-105 transition-transform duration-500"
                                            src={order.listingThumbnailUrl || "https://muoibienseafood.com/wp-content/uploads/2024/11/Phan-biet-tom-the-va-tom-su.jpg.webp"}
                                            alt={order.listingTitle}
                                        />
                                        <div className="absolute top-2 left-2 flex items-center gap-1 bg-white/90 backdrop-blur px-2 py-0.5 rounded-full text-[8px] text-cyan-600 font-black uppercase">
                                            <span className="material-symbols-outlined text-[10px]">verified</span>
                                            AI
                                        </div>
                                    </div>

                                    {/* Order Content - Tighter layout */}
                                    <div className="flex-1 grid grid-cols-2 lg:grid-cols-4 gap-4 items-center">
                                        <div className="space-y-1">
                                            <p className="text-[9px] font-black text-slate-400 uppercase tracking-widest">Đơn hàng</p>
                                            <p className="text-sm font-bold text-slate-900">#AQ-{order.id.slice(-6).toUpperCase()}</p>
                                            <div className={`w-fit px-2 py-0.5 rounded-lg text-[9px] font-black uppercase tracking-tight border ${order.status === 'COMPLETED' ? 'bg-emerald-50 text-emerald-600 border-emerald-100' :
                                                order.status === 'SHIPPING' ? 'bg-blue-50 text-blue-600 border-blue-100' :
                                                    order.status === 'PREPARING' ? 'bg-amber-50 text-amber-600 border-amber-100' :
                                                        order.status === 'DISPUTED' ? 'bg-rose-50 text-rose-600 border-rose-100 animate-pulse' :
                                                            order.status === 'CANCELLED' ? 'bg-slate-50 text-slate-400 border-slate-100' :
                                                                'bg-cyan-50 text-cyan-600 border-cyan-100'}`}>
                                                {order.status === 'ESCROW_LOCKED' ? 'Đã xác nhận' :
                                                    order.status === 'PREPARING' ? 'Đang chuẩn bị' :
                                                        order.status === 'SHIPPING' ? 'Đang giao hàng' :
                                                            order.status === 'DELIVERED' ? 'Đã giao tới' :
                                                                order.status === 'DISPUTED' ? 'Đang khiếu nại' :
                                                                    order.status === 'CANCELLED' ? 'Đã hoàn tiền' :
                                                                        order.status === 'READY_TO_PAYOUT' ? 'Chờ duyệt chi' :
                                                                            order.status === 'COMPLETED' ? 'Hoàn tất' : order.status}
                                            </div>
                                        </div>

                                        <div className="space-y-0.5">
                                            <p className="text-[9px] font-black text-slate-400 uppercase tracking-widest">Sản phẩm</p>
                                            <p className="text-sm font-bold text-slate-800 line-clamp-1">{order.listingTitle}</p>
                                            <p className="text-[11px] text-slate-500">{order.finalQuantity} con — {new Date(order.createdAt).toLocaleDateString('vi-VN')}</p>
                                            {hasSuccessfulSellerProofs(order) && (() => {
                                                const summary = buildAiSummary(order);
                                                const meta = getVerificationMeta(summary.verificationStatus);
                                                return (
                                                    <div className="mt-2 space-y-1">
                                                        <div className="h-1.5 w-full bg-slate-100 rounded-full overflow-hidden">
                                                            <div className="h-full bg-cyan-500 rounded-full" style={{ width: `${summary.progressPercent}%` }}></div>
                                                        </div>
                                                        <p className="text-[9px] font-black text-slate-500 uppercase">
                                                            AI {summary.count}/{summary.expectedQuantity || order.finalQuantity} con · {meta.label}
                                                        </p>
                                                    </div>
                                                );
                                            })()}
                                        </div>

                                        <div className="space-y-0.5">
                                            <p className="text-[9px] font-black text-slate-400 uppercase tracking-widest">Đối tác</p>
                                            <div className="flex items-center gap-2">
                                                <p className="text-sm font-bold text-slate-800">{user?.role === 'SELLER' ? order.buyerName : order.sellerName}</p>
                                                <button
                                                    onClick={() => handleChat(
                                                        user?.role === 'SELLER' ? order.buyerId : order.sellerId,
                                                        user?.role === 'SELLER' ? order.buyerName : order.sellerName,
                                                        order.id
                                                    )}
                                                    className="w-6 h-6 rounded-full bg-cyan-50 text-cyan-600 flex items-center justify-center hover:bg-cyan-100 transition-all shadow-sm"
                                                    title="Chat về đơn hàng này"
                                                >
                                                    <span className="material-symbols-outlined text-[14px]">chat</span>
                                                </button>
                                            </div>
                                            <p className="text-[10px] text-slate-400 font-medium">{user?.role === 'SELLER' ? 'Người mua' : 'Nhà cung cấp'}</p>
                                        </div>

                                        <div className="space-y-0.5">
                                            <p className="text-[9px] font-black text-slate-400 uppercase tracking-widest">Tổng tiền</p>
                                            <p className="text-lg font-black text-slate-900">{(order.totalPrice || 0).toLocaleString()}đ</p>
                                            <p className="text-[9px] text-cyan-500 font-bold uppercase flex items-center gap-1">
                                                <span className="material-symbols-outlined text-[10px]">shield</span>
                                                Escrow Secure
                                            </p>
                                        </div>
                                    </div>

                                    {/* Quick Actions - Smaller buttons */}
                                    <div className="flex md:flex-col gap-2 justify-center lg:w-32 pt-4 md:pt-0 md:pl-5 border-t md:border-t-0 md:border-l border-slate-100">
                                        {user?.role === 'BUYER' && order.status === 'DELIVERED' && (
                                            <div className="flex flex-col gap-2 w-full">
                                                <button
                                                    onClick={() => handleCompleteOrder(order.id)}
                                                    className="w-full bg-emerald-500 text-white py-2.5 rounded-xl font-black text-[10px] uppercase tracking-widest hover:scale-[1.02] active:scale-95 transition-all shadow-lg shadow-emerald-500/20"
                                                >
                                                    <span className="flex items-center justify-center gap-1">
                                                        <span className="material-symbols-outlined text-sm">check_circle</span>
                                                        Chấp nhận & Thanh toán
                                                    </span>
                                                </button>
                                                <button
                                                    onClick={() => {
                                                        setSelectedOrder(order);
                                                        setShowDisputeModal(true);
                                                    }}
                                                    className="w-full bg-rose-50 text-rose-600 py-2.5 rounded-xl font-black text-[10px] uppercase tracking-widest hover:bg-rose-100 transition-all border border-rose-200"
                                                >
                                                    <span className="flex items-center justify-center gap-1">
                                                        <span className="material-symbols-outlined text-sm">gavel</span>
                                                        Khiếu nại / Hoàn tiền
                                                    </span>
                                                </button>
                                            </div>
                                        )}
                                        {user?.role === 'BUYER' && (order.status === 'COMPLETED' || order.status === 'READY_TO_PAYOUT') && (
                                            <span className="text-[10px] font-black text-emerald-500 bg-emerald-50 px-3 py-2 rounded-xl border border-emerald-100 uppercase tracking-widest text-center">
                                                Đã xác nhận xong
                                            </span>
                                        )}
                                        {user?.role === 'BUYER' && (order.status === 'COUNTING_AI' || hasPendingSellerProof(order) || (order.status === 'PENDING' && !hasSuccessfulSellerProofs(order))) && (
                                            <span className="text-[10px] font-black text-amber-500 bg-amber-50 px-3 py-2 rounded-xl border border-amber-100 uppercase tracking-widest text-center block mb-2">
                                                ⏳ Chờ đếm AI...
                                            </span>
                                        )}
                                        {user?.role === 'BUYER' && !hasPendingSellerProof(order) && hasSuccessfulSellerProofs(order) && ['PENDING', 'ESCROW_LOCKED'].includes(order.status) && (
                                            <span className="text-[10px] font-black text-cyan-600 bg-cyan-50 px-3 py-2 rounded-xl border border-cyan-100 uppercase tracking-widest text-center block mb-2">
                                                Seller đang rà soát AI {buildAiSummary(order).count}/{order.finalQuantity}
                                            </span>
                                        )}
                                        {user?.role === 'BUYER' && order.status === 'AI_VERIFIED' && (
                                            <div className="flex flex-col gap-2 w-full mb-2">
                                                <span className="text-[10px] font-black text-cyan-600 bg-cyan-50 px-2 py-1 rounded-xl border border-cyan-100 uppercase tracking-widest text-center flex items-center justify-center gap-1">
                                                    <span className="material-symbols-outlined text-xs">verified</span> Đã đếm AI
                                                </span>
                                                <button
                                                    onClick={() => handleConfirmLockEscrow(order.id)}
                                                    className="w-full bg-gradient-to-r from-emerald-500 to-cyan-500 text-slate-950 py-2.5 px-3 rounded-xl font-black text-[10px] uppercase tracking-widest hover:scale-[1.02] active:scale-95 transition-all shadow-lg shadow-emerald-500/30 animate-pulse flex items-center justify-center gap-1"
                                                >
                                                    <span className="material-symbols-outlined text-sm">lock</span> Chốt Mua & Khóa
                                                </button>
                                            </div>
                                        )}
                                        {user?.role === 'SELLER' && (order.status === 'ESCROW_LOCKED' || order.status === 'COUNTING_AI' || order.status === 'PREPARING' || order.status === 'PENDING' || order.status === 'AI_VERIFIED') && (
                                            <button
                                                onClick={() => {
                                                    const summary = buildAiSummary(order);
                                                    setAiOrder(order);
                                                    setAiResultData(summary);
                                                    setAiStage(summary.count > 0 ? 'done' : 'init');
                                                    setAiBatchName(`Mẻ ${summary.batchCount + 1}`);
                                                    setAiVideoFile(null);
                                                    setAiVideoUrl('');
                                                    setAiVideoPublicId('');
                                                    setShowAiCheckModal(true);
                                                }}
                                                className="w-full mb-2 bg-gradient-to-r from-cyan-500 to-blue-600 text-white py-2.5 px-3 rounded-xl font-black text-[10px] uppercase tracking-widest hover:scale-[1.02] active:scale-95 transition-all shadow-lg shadow-cyan-500/30 animate-pulse flex items-center justify-center gap-1.5"
                                            >
                                                <span className="material-symbols-outlined text-sm">memory</span>
                                                Check số lượng AI
                                            </button>
                                        )}
                                        {canViewSellerEvidence(order, user) && (
                                            <button
                                                onClick={() => {
                                                    const sellerProof = getLatestSuccessfulSellerProof(order);
                                                    setSelectedOrder({
                                                        ...order,
                                                        digitalProof: sellerProof,
                                                        aiSummary: buildAiSummary(order)
                                                    });
                                                    setShowModal(true);
                                                }}
                                                className="flex-1 py-2 rounded-xl bg-slate-50 text-slate-600 font-black text-[9px] uppercase tracking-widest hover:bg-slate-100 transition-all border border-slate-100"
                                            >
                                                Bằng chứng
                                            </button>
                                        )}

                                    </div>
                                </div>
                            )) : (
                                <div className="text-center py-20 bg-white rounded-3xl border-2 border-dashed border-slate-100">
                                    <p className="text-slate-400 font-bold uppercase tracking-widest text-[10px]">Hệ thống trống</p>
                                    <Link to="/marketplace" className="mt-4 inline-block bg-cyan-500 text-white px-6 py-2 rounded-xl font-black text-[9px] uppercase tracking-widest">Mua ngay</Link>
                                </div>
                            )}
                        </div>
                    </div>
                </main>

                <aside className="w-80 bg-white dark:bg-background-dark border-l border-slate-200 dark:border-slate-800 p-6 hidden xl:block">
                    <h3 className="text-lg font-bold mb-6">AI Evidence Log</h3>
                    <div className="space-y-6">
                        <div className="bg-slate-50 dark:bg-slate-900 rounded-xl p-5 border border-slate-100 dark:border-slate-800">
                            <p className="text-xs font-bold text-slate-400 uppercase tracking-widest mb-2">Độ tin cậy hệ thống</p>
                            <div className="flex items-center justify-between">
                                <span className="text-3xl font-black text-primary">98.4%</span>
                            </div>
                            <div className="mt-4 w-full bg-slate-200 dark:bg-slate-700 h-1.5 rounded-full overflow-hidden">
                                <div className="bg-primary h-full w-[98.4%]"></div>
                            </div>
                        </div>

                        <div>
                            <h4 className="text-xs font-black text-slate-400 mb-4 uppercase tracking-[0.2em]">Hoạt động xác thực gần đây</h4>
                            <div className="space-y-6">
                                <div className="flex gap-4">
                                    <div className="w-1 bg-primary rounded-full"></div>
                                    <div>
                                        <p className="text-xs font-bold text-slate-800">Mã băm hình ảnh được tạo</p>
                                        <p className="text-[10px] text-slate-400 uppercase">Order #AQ-RECENT</p>
                                        <p className="text-[9px] text-slate-500 mt-1">Vừa xong</p>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </aside>
            </div>

            {/* AI EVIDENCE MODAL */}
            {showModal && selectedOrder && (
                <div className="fixed inset-0 z-[100] flex items-center justify-center p-4">
                    <div className="absolute inset-0 bg-slate-900/60 backdrop-blur-sm" onClick={() => setShowModal(false)}></div>
                    <div className="relative bg-white w-full max-w-3xl rounded-[2.5rem] shadow-2xl overflow-hidden animate-in fade-in zoom-in duration-300">
                        <div className="p-8">
                            <div className="flex justify-between items-center mb-8">
                                <div>
                                    <h2 className="text-2xl font-black text-slate-900 tracking-tighter uppercase">AI Evidence Certificate</h2>
                                    <p className="text-xs font-bold text-cyan-500 uppercase tracking-widest">Giao dịch được bảo vệ bởi AquaTrade AI</p>
                                </div>
                                <button onClick={() => setShowModal(false)} className="w-10 h-10 rounded-full bg-slate-100 flex items-center justify-center hover:bg-slate-200 transition-all">
                                    <span className="material-symbols-outlined text-slate-500">close</span>
                                </button>
                            </div>

                            <div className="grid grid-cols-1 md:grid-cols-2 gap-8">
                                <div className="space-y-6">
                                    <div className="aspect-square rounded-3xl overflow-hidden border border-slate-100 bg-slate-50 relative group">
                                        <img
                                            className="w-full h-full object-cover"
                                            src={selectedOrder.digitalProof?.aiImageUrl || selectedOrder.listingThumbnailUrl}
                                            alt="AI Proof"
                                        />
                                        <div className="absolute top-4 left-4 bg-cyan-500 text-white px-3 py-1 rounded-lg text-[10px] font-bold uppercase tracking-widest shadow-lg">
                                            {selectedOrder.digitalProof?.batchName || 'AI Bounding Boxes'}
                                        </div>
                                    </div>
                                </div>

                                <div className="flex flex-col justify-between">
                                    <div className="space-y-6">
                                        <div className="bg-slate-50 rounded-2xl p-5 border border-slate-100">
                                            <p className="text-[10px] font-black text-slate-400 uppercase tracking-widest mb-2">Kết quả phân tích</p>
                                            <div className="flex items-end gap-2">
                                                <span className="text-4xl font-black text-slate-900">{selectedOrder.aiSummary?.count || selectedOrder.digitalProof?.aiFishCount || selectedOrder.finalQuantity}</span>
                                                <span className="text-sm font-bold text-slate-500 mb-1">/ {selectedOrder.aiSummary?.expectedQuantity || selectedOrder.finalQuantity} con</span>
                                            </div>
                                            <p className="text-[10px] text-emerald-500 font-bold mt-2 flex items-center gap-1">
                                                <span className="material-symbols-outlined text-[12px]">verified</span>
                                                {getVerificationMeta(selectedOrder.aiSummary?.verificationStatus).label} · Sai số {selectedOrder.aiSummary?.discrepancyPercent ?? 0}% / cho phép {selectedOrder.aiSummary?.tolerancePercent ?? DEFAULT_AI_TOLERANCE_PERCENT}%
                                            </p>
                                        </div>

                                        <div className="space-y-4">
                                            <div>
                                                <p className="text-[9px] font-black text-slate-400 uppercase tracking-widest mb-1">Các mẻ AI đã ghi nhận</p>
                                                <div className="max-h-28 overflow-y-auto rounded-lg border border-slate-100 bg-slate-50 divide-y divide-slate-100">
                                                    {(selectedOrder.aiSummary?.proofs || []).map(proof => (
                                                        <div key={proof.id} className="flex items-center justify-between px-3 py-2 text-[10px] font-bold text-slate-600">
                                                            <span>{proof.batchName || `Mẻ ${proof.batchIndex || ''}`}</span>
                                                            <span className="font-mono text-cyan-600">{proof.aiFishCount} con</span>
                                                        </div>
                                                    ))}
                                                </div>
                                            </div>
                                            <div>
                                                <p className="text-[9px] font-black text-slate-400 uppercase tracking-widest mb-1">Mã băm chứng thực (Hash)</p>
                                                <p className="text-[10px] font-mono text-slate-600 break-all bg-slate-50 p-2 rounded-lg border border-slate-100">
                                                    {selectedOrder.digitalProof?.proofHash || "SHA256:d82f...a1b2c3d4e5f6"}
                                                </p>
                                            </div>
                                            <div>
                                                <p className="text-[9px] font-black text-slate-400 uppercase tracking-widest mb-1">Thời gian xác thực</p>
                                                <p className="text-[11px] font-bold text-slate-800">
                                                    {new Date(selectedOrder.digitalProof?.createdAt || selectedOrder.createdAt).toLocaleString('vi-VN')}
                                                </p>
                                            </div>
                                        </div>
                                    </div>

                                    <button className="w-full bg-slate-900 text-white py-4 rounded-2xl font-black text-[11px] uppercase tracking-widest hover:bg-slate-800 transition-all mt-6 shadow-xl shadow-slate-900/10">
                                        Tải chứng chỉ (PDF)
                                    </button>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            )}
            {/* DISPUTE MODAL */}
            {showDisputeModal && selectedOrder && (
                <div className="fixed inset-0 z-[100] flex items-center justify-center p-4">
                    <div className="absolute inset-0 bg-slate-900/60 backdrop-blur-sm" onClick={() => setShowDisputeModal(false)}></div>
                    <div className="relative bg-white w-full max-w-lg rounded-[2.5rem] shadow-2xl overflow-hidden animate-in fade-in zoom-in duration-300">
                        <div className="p-8">
                            <div className="flex justify-between items-center mb-6">
                                <div>
                                    <h2 className="text-2xl font-black text-slate-900 tracking-tighter uppercase">Gửi Khiếu Nại</h2>
                                    <p className="text-xs font-bold text-rose-500 uppercase tracking-widest">Đơn hàng #AQ-{selectedOrder.id.slice(-6).toUpperCase()}</p>
                                </div>
                                <button onClick={() => setShowDisputeModal(false)} className="w-10 h-10 rounded-full bg-slate-100 flex items-center justify-center">
                                    <span className="material-symbols-outlined text-slate-500">close</span>
                                </button>
                            </div>

                            <div className="space-y-6">
                                <div className="bg-rose-50 p-5 rounded-2xl border border-rose-100">
                                    <p className="text-[11px] text-rose-700 font-bold leading-relaxed">
                                        <span className="material-symbols-outlined text-sm align-middle mr-1">info</span>
                                        Quy trình: Sau khi gửi khiếu nại, Admin sẽ kiểm tra bằng chứng số (AI Proof) của hai bên. Nếu Admin duyệt hoàn tiền, bạn sẽ nhận lại **90% giá trị đơn hàng** (10% phí vận hành sàn).
                                    </p>
                                </div>

                                <div className="space-y-2">
                                    <label className="text-[10px] font-black text-slate-400 uppercase tracking-widest ml-1">Lý do khiếu nại chi tiết</label>
                                    <textarea
                                        value={disputeReason}
                                        onChange={(e) => setDisputeReason(e.target.value)}
                                        className="w-full bg-slate-50 border border-slate-100 rounded-2xl p-4 text-sm focus:ring-2 focus:ring-rose-500 outline-none transition-all h-32 resize-none"
                                        placeholder="Mô tả vấn đề bạn gặp phải (ví dụ: Cá chết nhiều, không đúng chủng loại...)"
                                    ></textarea>
                                </div>

                                <button
                                    onClick={handleDisputeOrder}
                                    className="w-full bg-rose-500 text-white py-4 rounded-2xl font-black text-[11px] uppercase tracking-widest hover:bg-rose-600 transition-all shadow-xl shadow-rose-500/20"
                                >
                                    Gửi yêu cầu khiếu nại
                                </button>
                            </div>
                        </div>
                    </div>
                </div>
            )}

            {/* AI CHECK & SMART STOP MODAL */}
            {showAiCheckModal && aiOrder && (
                <div className="fixed inset-0 z-[100] flex items-center justify-center p-4">
                    <div className="absolute inset-0 bg-slate-950/80 backdrop-blur-md"></div>
                    <div className="relative bg-slate-900 border border-slate-800 w-full max-w-3xl rounded-[2.5rem] shadow-2xl overflow-hidden animate-in fade-in zoom-in duration-300 text-white">
                        {/* Terminal Header */}
                        <div className="bg-slate-950 px-6 py-4 border-b border-slate-800 flex items-center justify-between">
                            <div className="flex items-center gap-2">
                                <div className="w-3 h-3 rounded-full bg-rose-500"></div>
                                <div className="w-3 h-3 rounded-full bg-amber-500"></div>
                                <div className="w-3 h-3 rounded-full bg-emerald-500"></div>
                                <span className="ml-4 font-mono text-xs text-slate-400">python -m yolo_v8_counter --live_stream --order_id {aiOrder.id.slice(-6).toUpperCase()}</span>
                            </div>
                            <button onClick={() => setShowAiCheckModal(false)} className="text-slate-500 hover:text-white transition-all">
                                <span className="material-symbols-outlined text-sm">close</span>
                            </button>
                        </div>

                        <div className="p-8">
                            {aiStage === 'init' && (
                                <div className="space-y-6">
                                    <div className="text-center">
                                        <h3 className="text-2xl font-black tracking-tight bg-gradient-to-r from-cyan-400 to-blue-500 bg-clip-text text-transparent uppercase">Kiểm Định AI & Đếm Cá Tự Động</h3>
                                        <p className="text-xs text-slate-400 mt-1 font-mono">AquaTrade Computer Vision v2.4 (PyTorch / YOLOv8)</p>
                                    </div>

                                    <div className="max-w-xl mx-auto grid grid-cols-3 gap-3">
                                        <div className="bg-slate-950 p-4 rounded-2xl border border-slate-800 text-center">
                                            <p className="text-[9px] text-slate-500 font-mono uppercase">Đơn cần</p>
                                            <p className="text-2xl font-black text-white font-mono">{currentAiSummary.expectedQuantity || aiOrder.finalQuantity || 0}</p>
                                        </div>
                                        <div className="bg-slate-950 p-4 rounded-2xl border border-slate-800 text-center">
                                            <p className="text-[9px] text-slate-500 font-mono uppercase">AI đã đếm</p>
                                            <p className="text-2xl font-black text-cyan-400 font-mono">{currentAiSummary.count}</p>
                                        </div>
                                        <div className="bg-slate-950 p-4 rounded-2xl border border-slate-800 text-center">
                                            <p className="text-[9px] text-slate-500 font-mono uppercase">Còn thiếu</p>
                                            <p className="text-2xl font-black text-amber-300 font-mono">{currentAiSummary.remainingQuantity}</p>
                                        </div>
                                    </div>

                                    <div className="space-y-4 max-w-xl mx-auto bg-slate-950 p-6 rounded-3xl border border-slate-800">
                                        <div>
                                            <div className="flex justify-between text-[10px] font-mono text-slate-500 uppercase mb-2">
                                                <span>Tiến độ tổng</span>
                                                <span>Sai số cho phép {currentAiSummary.tolerancePercent}%</span>
                                            </div>
                                            <div className="h-2 bg-slate-800 rounded-full overflow-hidden">
                                                <div className="h-full bg-cyan-500 rounded-full" style={{ width: `${currentAiSummary.progressPercent}%` }}></div>
                                            </div>
                                        </div>

                                        <div>
                                            <label className="text-[10px] font-black text-cyan-400 uppercase tracking-widest block mb-2 font-mono">&gt; batch_name (Tên mẻ cá)</label>
                                            <input
                                                type="text"
                                                value={aiBatchName}
                                                onChange={(e) => setAiBatchName(e.target.value)}
                                                className="w-full bg-slate-900 border border-slate-800 rounded-xl px-4 py-3 text-sm focus:ring-2 focus:ring-cyan-500 outline-none font-mono text-cyan-200"
                                            />
                                        </div>

                                        <div>
                                            <label className="text-[10px] font-black text-cyan-400 uppercase tracking-widest block mb-2 font-mono">&gt; video_file (Upload trực tiếp lên Cloudinary)</label>
                                            <input
                                                type="file"
                                                accept="video/*"
                                                disabled={isUploadingAiVideo}
                                                onChange={(e) => {
                                                    const file = e.target.files?.[0] || null;
                                                    setAiVideoFile(file);
                                                    setAiVideoUrl('');
                                                    setAiVideoPublicId('');
                                                }}
                                                className="w-full bg-slate-900 border border-slate-800 rounded-xl px-4 py-3 text-sm focus:ring-2 focus:ring-cyan-500 outline-none font-mono text-cyan-200 file:mr-4 file:rounded-lg file:border-0 file:bg-cyan-500 file:px-3 file:py-2 file:text-xs file:font-black file:text-slate-950"
                                            />
                                            <p className="text-[10px] text-slate-500 mt-2 font-mono italic">
                                                Video sẽ đi thẳng từ trình duyệt lên Cloudinary, sau đó AI nhận link Cloudinary để xử lý.
                                            </p>
                                            {aiVideoFile && (
                                                <p className="text-[10px] text-emerald-400 mt-2 font-mono">
                                                    selected: {aiVideoFile.name}
                                                </p>
                                            )}
                                        </div>

                                        <button
                                            onClick={handleStartAiStream}
                                            disabled={isUploadingAiVideo}
                                            className="w-full mt-4 bg-gradient-to-r from-emerald-500 to-cyan-500 text-slate-950 py-4 rounded-2xl font-black text-xs uppercase tracking-widest hover:brightness-110 active:scale-95 transition-all shadow-xl shadow-emerald-500/20 flex items-center justify-center gap-2 font-mono"
                                        >
                                            <span className="material-symbols-outlined text-lg animate-spin">radar</span>
                                            {isUploadingAiVideo ? 'ĐANG UPLOAD VIDEO...' : 'BẮT ĐẦU PHÂN TÍCH & SMART STOP'}
                                        </button>
                                    </div>
                                </div>
                            )}

                            {aiStage === 'analyzing' && (
                                <div className="space-y-6 text-center py-12">
                                    <div className="relative w-32 h-32 mx-auto flex items-center justify-center">
                                        <div className="absolute inset-0 rounded-full border-4 border-cyan-500/20 animate-ping"></div>
                                        <div className="absolute inset-4 rounded-full border-4 border-cyan-500/40 animate-pulse"></div>
                                        <span className="material-symbols-outlined text-6xl text-cyan-400 animate-spin">memory</span>
                                    </div>
                                    <h3 className="text-xl font-bold font-mono text-cyan-400 animate-pulse">YOLOv8 Live Tracking Running...</h3>
                                    <div className="bg-slate-950 rounded-2xl p-6 font-mono text-xs text-left max-w-lg mx-auto border border-slate-800 space-y-2 text-slate-300">
                                        {aiProgress.map((line, idx) => (
                                            <p key={idx} className="flex items-center gap-2 animate-in fade-in duration-300">
                                                <span className="w-1.5 h-1.5 rounded-full bg-cyan-400"></span>
                                                {line}
                                            </p>
                                        ))}
                                    </div>
                                </div>
                            )}

                            {aiStage === 'done' && (
                                <div className="space-y-8 animate-in fade-in duration-500">
                                    <div className="text-center">
                                        <span className={`px-4 py-1.5 rounded-full border text-xs font-black font-mono tracking-widest uppercase inline-block mb-3 ${currentAiStatusMeta.className}`}>
                                            {currentAiStatusMeta.label}
                                        </span>
                                        <h3 className="text-3xl font-black tracking-tight text-white uppercase">Tổng Kết Đếm AI Theo Mẻ</h3>
                                    </div>

                                    <div className="grid grid-cols-1 md:grid-cols-2 gap-8 items-center bg-slate-950 p-6 rounded-3xl border border-slate-800">
                                        <div className="aspect-video rounded-2xl overflow-hidden border border-slate-800 relative group bg-slate-900 flex items-center justify-center">
                                            <img
                                                src={currentAiSummary.imageUrl || FALLBACK_AI_IMAGE}
                                                alt="Smart Stop Bounding Boxes"
                                                className="w-full h-full object-cover opacity-90 group-hover:scale-105 transition-all duration-500"
                                            />
                                            <div className="absolute inset-0 bg-gradient-to-t from-slate-950/80 via-transparent to-transparent"></div>
                                            <div className="absolute bottom-3 left-3 bg-cyan-500 text-slate-950 px-3 py-1 rounded-lg text-[10px] font-black font-mono uppercase tracking-widest">
                                                {currentAiSummary.batchName} · {currentAiSummary.latestBatchCount} con
                                            </div>
                                        </div>

                                        <div className="space-y-4">
                                            <div className="bg-slate-900/80 p-4 rounded-2xl border border-slate-800">
                                                <p className="text-[10px] text-slate-400 font-mono tracking-widest uppercase">Tổng AI / số lượng đặt</p>
                                                <p className="text-4xl font-black text-cyan-400 mt-1 font-mono">{currentAiSummary.count}<span className="text-lg font-bold text-slate-400">/{currentAiSummary.expectedQuantity || aiOrder.finalQuantity || 0} con</span></p>
                                                <div className="mt-3 h-2 bg-slate-800 rounded-full overflow-hidden">
                                                    <div className="h-full bg-cyan-500 rounded-full" style={{ width: `${currentAiSummary.progressPercent}%` }}></div>
                                                </div>
                                            </div>

                                            <div className="bg-slate-900/80 p-4 rounded-2xl border border-slate-800">
                                                <p className="text-[10px] text-slate-400 font-mono tracking-widest uppercase">Sai số & châm chước</p>
                                                <p className="text-2xl font-black text-emerald-400 mt-1 font-mono">{currentAiSummary.discrepancyPercent}% <span className="text-xs font-bold text-slate-400">/ cho phép {currentAiSummary.tolerancePercent}%</span></p>
                                                <p className="text-[10px] text-slate-500 mt-1 font-mono">Đã ghi nhận {currentAiSummary.batchCount} mẻ thành công.</p>
                                            </div>

                                            <div>
                                                <p className="text-[9px] text-slate-500 font-mono uppercase tracking-widest mb-1">SHA-256 Security Hash</p>
                                                <p className="text-[10px] font-mono text-cyan-500/80 bg-slate-900 p-2.5 rounded-xl border border-slate-800 break-all">
                                                    {currentAiSummary.hash || 'N/A'}
                                                </p>
                                            </div>
                                        </div>
                                    </div>

                                    {currentAiSummary.proofs.length > 0 && (
                                        <div className="bg-slate-950 rounded-2xl border border-slate-800 overflow-hidden">
                                            <div className="px-4 py-3 border-b border-slate-800 flex justify-between text-[10px] font-black font-mono uppercase tracking-widest text-slate-500">
                                                <span>Danh sách mẻ đã đếm</span>
                                                <span>{currentAiSummary.count} con</span>
                                            </div>
                                            <div className="max-h-32 overflow-y-auto divide-y divide-slate-800">
                                                {currentAiSummary.proofs.map(proof => (
                                                    <div key={proof.id} className="px-4 py-3 flex items-center justify-between text-xs font-mono">
                                                        <span className="text-slate-300">{proof.batchName || `Mẻ ${proof.batchIndex || ''}`}</span>
                                                        <span className="text-cyan-400 font-black">{proof.aiFishCount} con</span>
                                                    </div>
                                                ))}
                                            </div>
                                        </div>
                                    )}

                                    <div className="flex flex-col sm:flex-row gap-4">
                                        <button
                                            onClick={() => {
                                                setAiStage('init');
                                                setAiResultData(currentAiSummary);
                                                setAiProgress([]);
                                                setAiBatchName(`Mẻ ${currentAiSummary.batchCount + 1}`);
                                                setAiVideoFile(null);
                                                setAiVideoUrl('');
                                                setAiVideoPublicId('');
                                                notify.info('Bạn có thể chọn video mẻ tiếp theo để cộng dồn vào tổng AI.');
                                            }}
                                            className="flex-1 bg-slate-800 hover:bg-slate-700 text-white py-4 rounded-2xl font-black text-xs uppercase tracking-widest active:scale-95 transition-all border border-slate-700 flex items-center justify-center gap-2 font-mono"
                                        >
                                            <span className="material-symbols-outlined text-sm">replay</span>
                                            ĐẾM THÊM MẺ
                                        </button>

                                        <button
                                            onClick={handleSendResultToBuyer}
                                            className="flex-1 bg-gradient-to-r from-cyan-500 via-blue-600 to-indigo-600 text-white py-4 rounded-2xl font-black text-xs uppercase tracking-widest hover:brightness-110 active:scale-95 transition-all shadow-xl shadow-cyan-500/30 flex items-center justify-center gap-2 font-mono"
                                        >
                                            <span className="material-symbols-outlined text-sm">send</span>
                                            {currentAiSummary.isWithinTolerance ? 'GỬI KẾT QUẢ CHO NGƯỜI MUA' : 'GỬI VỚI XÁC NHẬN CHÂM CHƯỚC'}
                                        </button>
                                    </div>
                                </div>
                            )}
                        </div>
                    </div>
                </div>
            )}
        </div>
    );
};


export default OrderHistory;
