import React, { useState, useEffect } from 'react';
import { Link } from 'react-router-dom';
import AdminLayout from './layout/AdminLayout';
import api from '../../services/api';
import realtimeClient from '../../services/realtimeClient';
import { notify } from '../../utils/toast';
import { uploadVideoToCloudinary } from '../../utils/cloudinaryUpload';
import { getSafeImageUrl, handleImageError } from '../../utils/imageUtils';

const ORDER_REFRESH_EVENT_TYPES = new Set([
    'ORDER_STATUS_CHANGED',
    'PAYOUT_APPROVED',
    'DISPUTE_CREATED',
    'AI_COUNT_STARTED',
    'AI_COUNT_DONE',
    'AI_COUNT_FAILED'
]);

const DEFAULT_AI_TOLERANCE_PERCENT = 10;
const FALLBACK_AI_IMAGE = 'https://images.unsplash.com/photo-1522069169874-c58ec4b76be5?w=800';

const emptyAiSummary = {
    count: 0,
    biomass: 0,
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
    batchName: 'Me 1',
    batchExpectedQuantity: 0,
    remainingQuantity: 0,
    isWithinTolerance: false,
    proofs: []
};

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
        MATCHED: { label: 'Khop hoan toan', className: 'bg-emerald-500/20 text-emerald-300 border-emerald-500/40' },
        ACCEPTABLE: { label: 'Trong sai so cho phep', className: 'bg-cyan-500/20 text-cyan-300 border-cyan-500/40' },
        NEEDS_MORE: { label: 'Can dem them me', className: 'bg-amber-500/20 text-amber-300 border-amber-500/40' },
        NEEDS_REVIEW: { label: 'Can xac nhan cham chuoc', className: 'bg-rose-500/20 text-rose-300 border-rose-500/40' },
        NO_PROOF: { label: 'Chua co bang chung', className: 'bg-slate-500/20 text-slate-300 border-slate-500/40' },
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
    const batchName = payload?.batchName ?? latestProof?.batchName ?? fallback?.batchName ?? `Me ${batchIndex}`;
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

const AdminDashboard = () => {
    const [user, setUser] = useState({ fullName: '', role: '' });
    const [pendingListings, setPendingListings] = useState([]);
    const [isLoading, setIsLoading] = useState(false);

    const [selectedListing, setSelectedListing] = useState(null);
    const [users, setUsers] = useState([]);
    const [stats, setStats] = useState({
        totalRevenue: 0,
        totalUsers: 0,
        openDisputes: 0,
        aiAccuracy: 99.98,
        activeListings: 0,
        pendingVerifications: 0
    });
    const [sellerStats, setSellerStats] = useState({
        totalSales: 0,
        totalListings: 0,
        pendingOrders: 0,
        shopRating: 4.9
    });
    const [sellerOrders, setSellerOrders] = useState([]);
    const [pendingDeposits, setPendingDeposits] = useState([]);
    const [pendingOrders, setPendingOrders] = useState([]);

    // AI Check state
    const [showAiCheckModal, setShowAiCheckModal] = useState(false);
    const [aiOrder, setAiOrder] = useState(null);
    const [aiStage, setAiStage] = useState('init');
    const [aiBatchName, setAiBatchName] = useState('');
    const [aiVideoUrl, setAiVideoUrl] = useState('');
    const [aiVideoPublicId, setAiVideoPublicId] = useState('');
    const [aiVideoFile, setAiVideoFile] = useState(null);
    const [isUploadingAiVideo, setIsUploadingAiVideo] = useState(false);
    const [aiProgress, setAiProgress] = useState([]);
    const [aiResultData, setAiResultData] = useState(emptyAiSummary);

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
            const batchName = aiBatchName?.trim() || `Me ${currentSummary.batchCount + 1}`;

            if (currentSummary.expectedQuantity > 0 && currentSummary.remainingQuantity <= 0) {
                const confirmed = await notify.confirm(
                    'Tong AI da du so luong',
                    `He thong dang ghi nhan ${currentSummary.count}/${currentSummary.expectedQuantity} con. Ban van muon dem them mot me nua de bo sung bang chung?`,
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
            if (user?.role === 'ADMIN') fetchPendingOrders();
            else fetchSellerOrders();
            
            setAiResultData(null); // Reset dữ liệu cũ để tránh hiển thị stale result
            setAiStage('analyzing');
            setAiProgress([
                ` [Me] ${batchName} - ky vong khoang ${batchExpectedQuantity || 'N/A'} con.`,
                ` [Tong] Da co ${currentSummary.count}/${currentSummary.expectedQuantity || aiOrder?.finalQuantity || 0} con truoc me nay.`,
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
                            ` [Tong AI] ${summary.count}/${summary.expectedQuantity || 0} con (${summary.progressPercent}%).`,
                            ' [Xác thực] Mã số băm bảo mật SHA-256 đã được đính kèm.'
                        ]);
                        
                        setAiResultData(summary);
                        setAiBatchName(`Me ${summary.batchCount + 1}`);
                        refreshVisibleOrders();
                        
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
                        if (user?.role === 'ADMIN') fetchPendingOrders();
                        else fetchSellerOrders();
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
                notify.error('Chua co me AI thanh cong de gui cho nguoi mua.');
                return;
            }

            if (!summary.isWithinTolerance) {
                const confirmed = await notify.confirm(
                    'Tong AI dang lech ngoai sai so',
                    `Tong AI hien la ${summary.count}/${summary.expectedQuantity} con, lech ${summary.discrepancyPercent}% (cho phep ${summary.tolerancePercent}%). Ban van muon xac nhan/cham chuoc va gui ket qua nay cho nguoi mua?`,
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
            refreshVisibleOrders();
        } catch (err) {
            notify.error(err.response?.data?.message || 'Có lỗi xảy ra khi gửi kết quả');
        }
    };

    useEffect(() => {
        const storedUser = JSON.parse(localStorage.getItem('user')) || {};
        setUser(storedUser);

        if (storedUser.role === 'ADMIN') {
            fetchPendingListings();
            fetchUsers();
            fetchStats();
            fetchPendingDeposits();
            fetchPendingOrders();
        } else if (storedUser.role === 'SELLER') {
            fetchSellerStats(storedUser.userId);
            fetchSellerOrders();
        }
    }, []);

    const fetchPendingDeposits = async () => {
        try {
            const response = await api.get('/users/me/wallet/admin/pending');
            if (response.data.status === 'success') {
                setPendingDeposits(response.data.data);
            }
        } catch (error) {
            console.error("Failed to fetch pending deposits", error);
        }
    };

    const handleApproveDeposit = async (id) => {
        const confirmed = await notify.confirm('Xác nhận?', 'Bạn có chắc chắn muốn duyệt yêu cầu nạp tiền này?');
        if (!confirmed) return;
        try {
            const response = await api.post(`/users/me/wallet/admin/approve/${id}`);
            if (response.data.status === 'success') {
                notify.success('Thành công!');
                fetchPendingDeposits();
                fetchStats();
            }
        } catch (error) {
            notify.error('Lỗi: ' + (error.response?.data?.message || error.message));
        }
    };

    const handleRejectDeposit = async (id) => {
        const reason = prompt('Lý do từ chối:');
        if (!reason) return;
        try {
            const response = await api.post(`/users/me/wallet/admin/reject/${id}`);
            if (response.data.status === 'success') {
                alert('Đã từ chối yêu cầu nạp tiền.');
                fetchPendingDeposits();
            }
        } catch (error) {
            notify.error('Lỗi: ' + (error.response?.data?.message || error.message));
        }
    };

    const fetchSellerOrders = async () => {
        try {
            const response = await api.get('/orders/seller');
            if (response.data.status === 'success') {
                setSellerOrders(response.data.data);
            }
        } catch (error) {
            console.error("Failed to fetch seller orders", error);
        }
    };

    const fetchPendingOrders = async () => {
        try {
            const response = await api.get('/orders/escrow-details');
            if (response.data.status === 'success') {
                // Hiển thị đơn hàng đang chờ duyệt HOẶC đang trong quá trình vận chuyển HOẶC chờ giải ngân
                const shippingStatuses = ['ESCROW_LOCKED', 'PREPARING', 'COUNTING_AI', 'AI_VERIFIED', 'SHIPPING', 'DELIVERED', 'READY_TO_PAYOUT'];
                setPendingOrders(response.data.data.filter(o => shippingStatuses.includes(o.status)));
            }
        } catch (error) {
            console.error("Failed to fetch pending orders", error);
        }
    };

    const refreshVisibleOrders = () => {
        if (user?.role === 'ADMIN') {
            fetchPendingOrders();
            fetchStats();
        } else {
            fetchSellerOrders();
        }
    };

    useEffect(() => {
        refreshVisibleOrders();
        const interval = setInterval(() => {
            refreshVisibleOrders();
        }, 5000);
        return () => clearInterval(interval);
    }, [user?.role]);

    useEffect(() => {
        if (!aiOrder?.id || aiStage !== 'analyzing') return;

        return realtimeClient.subscribeOrder(aiOrder.id, (event) => {
            const payload = event.payload || {};

            if (event.eventType === 'AI_COUNT_STARTED') {
                setAiProgress(prev => [...prev, ' [Realtime] AI count job accepted by core-backend.']);
                return;
            }

            if (event.eventType === 'AI_COUNT_DONE') {
                const summary = buildAiSummary(aiOrder, payload, aiResultData);
                setAiProgress(prev => [
                    ...prev,
                    ` [Realtime] ${summary.batchName} counted ${summary.latestBatchCount} fish.`,
                    ` [Total] AI total is now ${summary.count}/${summary.expectedQuantity || aiOrder?.finalQuantity || 0} fish (${summary.discrepancyPercent}% discrepancy).`,
                    ' [Verify] Security hash was attached to the latest proof.'
                ]);
                setAiResultData(summary);
                setAiBatchName(`Me ${summary.batchCount + 1}`);
                refreshVisibleOrders();
                setTimeout(() => {
                    setAiStage('done');
                    notify.success('He thong dem AI da hoan tat dem so luong!');
                }, 800);
                return;
            }

            if (event.eventType === 'AI_COUNT_FAILED') {
                const message = payload.reason || payload.message || 'AI service failed before completion.';
                setAiProgress(prev => [...prev, ` [FAILED] ${message}`]);
                notify.error(message);
                setAiStage('init');
                refreshVisibleOrders();
            }
        });
    }, [aiOrder?.id, aiStage, user?.role]);

    useEffect(() => {
        const orderIds = Array.from(new Set([
            ...sellerOrders.map(order => order.id),
            ...pendingOrders.map(order => order.id)
        ].filter(Boolean)));

        const unsubscribers = orderIds.map(orderId => realtimeClient.subscribeOrder(orderId, (event) => {
            if (ORDER_REFRESH_EVENT_TYPES.has(event.eventType)) {
                refreshVisibleOrders();
            }
        }));

        let adminUnsub = null;
        if (user?.role === 'ADMIN') {
            adminUnsub = realtimeClient.subscribe('/topic/admin/orders', (event) => {
                refreshVisibleOrders();
            });
        }

        return () => {
            unsubscribers.forEach(unsubscribe => unsubscribe());
            if (adminUnsub) adminUnsub();
        };
    }, [sellerOrders, pendingOrders, user?.role]);

    const handleUpdateStatus = async (orderId, newStatus) => {
        try {
            const response = await api.put(`/orders/${orderId}/status?status=${newStatus}`);
            if (response.data.status === 'success') {
                notify.success('Cập nhật trạng thái thành công!');
                if (user.role === 'ADMIN') fetchPendingOrders();
                else fetchSellerOrders();
            }
        } catch (error) {
            notify.error('Lỗi: ' + (error.response?.data?.message || error.message));
        }
    };

    const handleApproveOrder = async (orderId, currentQty) => {
        const finalQty = prompt("Xác nhận số lượng cá giống thực tế (Admin duyệt):", currentQty);
        if (finalQty === null) return;

        try {
            const response = await api.post(`/orders/${orderId}/review?finalQuantity=${finalQty}`);
            if (response.data.status === 'success') {
                alert('Đã phê duyệt số lượng đơn hàng thành công!');
                fetchPendingOrders();
                fetchStats();
            }
        } catch (error) {
            notify.error('Lỗi: ' + (error.response?.data?.message || error.message));
        }
    };

    const handleRespondDispute = async (orderId) => {
        const comment = prompt("Nhập phản hồi cho khiếu nại này:");
        if (!comment) return;

        try {
            const response = await api.post(`/orders/${orderId}/respond-dispute?comment=${encodeURIComponent(comment)}`);
            if (response.data.status === 'success') {
                notify.success('Đã gửi phản hồi thành công!');
                if (user.role === 'ADMIN') fetchPendingOrders();
                else fetchSellerOrders();
            }
        } catch (error) {
            notify.error('Lỗi: ' + (error.response?.data?.message || error.message));
        }
    };

    const handleApprovePayout = async (orderId) => {
        if (!window.confirm("Xác nhận giải ngân tiền cho Người bán? Hành động này không thể hoàn tác.")) return;

        try {
            const response = await api.post(`/orders/${orderId}/approve-payout`);
            if (response.data.status === 'success') {
                notify.success('Đã giải ngân tiền thành công!');
                fetchPendingOrders();
                fetchStats();
            }
        } catch (error) {
            notify.error('Lỗi: ' + (error.response?.data?.message || error.message));
        }
    };

    const handleRefundOrder = async (orderId) => {
        const confirmed = await notify.confirm(
            'Xác nhận hoàn tiền?',
            'Bạn có chắc chắn muốn phê duyệt hoàn tiền (90%) cho đơn hàng này? Thao tác này không thể hoàn tác.',
            'warning'
        );
        if (!confirmed) return;

        try {
            const response = await api.post(`/orders/${orderId}/refund`);
            if (response.data.status === 'success') {
                notify.success('Đã hoàn tiền thành công!');
                if (user.role === 'ADMIN') fetchPendingOrders();
                else fetchSellerOrders();
                fetchStats();
            }
        } catch (error) {
            notify.error('Lỗi: ' + (error.response?.data?.message || error.message));
        }
    };

    const fetchStats = async () => {
        try {
            const response = await api.get('/admin/stats');
            if (response.data.status === 'success') {
                console.log("Admin Stats Received:", response.data.data);
                setStats(response.data.data);
            }
        } catch (error) {
            console.error("Failed to fetch admin stats", error);
        }
    };

    const fetchSellerStats = async (sellerId) => {
        try {
            const response = await api.get(`/seller/${sellerId}/stats`);
            if (response.data.status === 'success') {
                console.log("Seller Stats Received:", response.data.data);
                setSellerStats(response.data.data);
            }
        } catch (error) {
            console.error("Failed to fetch seller stats", error);
        }
    };

    const fetchUsers = async () => {
        try {
            const response = await api.get('/admin/users');
            if (response.data.status === 'success') {
                setUsers(response.data.data);
            }
        } catch (error) {
            console.error("Failed to fetch users", error);
        }
    };

    const fetchPendingListings = async () => {
        setIsLoading(true);
        try {
            const response = await api.get('/admin/listings/pending');
            if (response.data.status === 'success') {
                setPendingListings(response.data.data.slice(0, 3));
            }
        } catch (error) {
            console.error("Failed to fetch pending listings", error);
        } finally {
            setIsLoading(false);
        }
    };

    const handleToggleUserStatus = async (userId, isActive) => {
        try {
            const response = await api.put(`/admin/users/${userId}/status`, {
                newStatus: isActive ? 'INACTIVE' : 'ACTIVE'
            });
            if (response.data.status === 'success') {
                alert(isActive ? 'Đã khóa tài khoản!' : 'Đã mở khóa tài khoản!');
                fetchUsers();
                fetchStats(); // Cập nhật lại con số tổng quan
            }
        } catch (error) {
            notify.error('Lỗi: ' + (error.response?.data?.message || error.message));
        }
    };

    const handleVerify = async (userId, approved) => {
        try {
            await api.put(`/admin/users/${userId}/verify?approved=${approved}`);
            notify.success(approved ? 'Đã phê duyệt xác thực thành công!' : 'Đã từ chối xác thực.');
            fetchUsers();
        } catch (error) {
            notify.error('Lỗi khi cập nhật xác thực: ' + (error.response?.data?.message || error.message));
        }
    };

    const handleModerate = async (id, status) => {
        let note = '';
        if (status === 'REJECTED') {
            note = prompt('Lý do từ chối sản phẩm này:');
            if (!note) return;
        }

        try {
            const response = await api.put(`/admin/listings/${id}/moderate`, {
                moderationStatus: status,
                moderationNote: note
            });
            if (response.data.status === 'success') {
                alert(status === 'AVAILABLE' ? 'Đã phê duyệt sản phẩm!' : 'Đã từ chối sản phẩm.');
                setSelectedListing(null);
                fetchPendingListings();
                fetchStats(); // Cập nhật lại con số tổng quan (ví dụ: số sản phẩm đang bán)
            }
        } catch (error) {
            alert('Có lỗi xảy ra: ' + (error.response?.data?.message || error.message));
        }
    };

    const currentAiSummary = buildAiSummary(aiOrder, {}, aiResultData || {});
    const currentAiStatusMeta = getVerificationMeta(currentAiSummary.verificationStatus);
    const isAdmin = user.role === 'ADMIN';

    return (
        <AdminLayout>
            <div className="p-8 flex-1 space-y-8 max-w-[1600px] mx-auto w-full">
                {/* Highly Visible Role Banner */}
                <div className={`w-full py-4 px-6 rounded-2xl mb-8 flex items-center justify-between border-2 shadow-2xl ${isAdmin
                    ? 'bg-cyan-500/10 border-cyan-500/30 text-cyan-700'
                    : 'bg-orange-500/10 border-orange-500/30 text-orange-700'
                    }`}>
                    <div className="flex items-center gap-4">
                        <div className={`p-3 rounded-xl ${isAdmin ? 'bg-cyan-500 text-white' : 'bg-orange-500 text-white'}`}>
                            <span className="material-symbols-outlined text-2xl font-icon">
                                {isAdmin ? 'shield_person' : 'store'}
                            </span>
                        </div>
                        <div>
                            <p className="text-[10px] font-black uppercase tracking-[0.2em] opacity-60">Quyền hạn hiện tại</p>
                            <h2 className="text-xl font-black uppercase tracking-tighter">
                                {isAdmin ? 'Hệ thống Quản trị viên (Admin)' : 'Cổng thông tin Người bán (Seller)'}
                            </h2>
                        </div>
                    </div>
                    <div className="hidden md:flex items-center gap-2 px-4 py-2 bg-white/50 backdrop-blur-sm rounded-full border border-current opacity-40">
                        <span className="w-2 h-2 rounded-full bg-current animate-ping"></span>
                        <span className="text-[10px] font-bold uppercase tracking-widest">Live Session Active</span>
                    </div>
                </div>

                {/* Verification Alert Banner */}
                {isAdmin && stats.pendingVerifications > 0 && (
                    <div className="bg-amber-50 border-l-4 border-amber-500 p-4 rounded-r-xl shadow-sm animate-in slide-in-from-top duration-500">
                        <div className="flex items-center justify-between">
                            <div className="flex items-center gap-3">
                                <div className="p-2 bg-amber-500 text-white rounded-lg animate-pulse">
                                    <span className="material-symbols-outlined text-xl">verified_user</span>
                                </div>
                                <div>
                                    <p className="text-sm font-bold text-amber-900">Có {stats.pendingVerifications} yêu cầu xác thực tài khoản mới!</p>
                                    <p className="text-xs text-amber-700">Vui lòng kiểm tra danh sách người dùng để phê duyệt hoặc từ chối.</p>
                                </div>
                            </div>
                            <Link to="/admin/users" className="px-4 py-2 bg-white text-amber-700 text-[10px] font-black uppercase tracking-widest rounded-lg border border-amber-200 hover:bg-amber-100 transition-colors">
                                Xem ngay
                            </Link>
                        </div>
                    </div>
                )}

                {/* Section Title */}
                <div className="flex flex-col md:flex-row md:justify-between md:items-end gap-4">
                    <div>
                        <h2 className="text-2xl font-extrabold tracking-tight text-slate-900">
                            {isAdmin ? 'Tổng quan hệ thống' : 'Bảng điều khiển Người bán'}
                            <span className="text-[#13ecc8] font-bold text-sm ml-2 bg-[#13ecc8]/10 px-2 py-0.5 rounded">
                                {isAdmin ? 'Precision Hydrosphere v2.4' : 'Seller Hub v1.0'}
                            </span>
                        </h2>
                        <p className="text-slate-500 text-sm mt-1">
                            {isAdmin ? 'Real-time logistics and AI verification telemetry.' : 'Theo dõi hiệu quả kinh doanh và quản lý đơn hàng của bạn.'}
                        </p>
                    </div>
                    <div className="flex gap-2">
                        <div className="flex items-center gap-2 bg-white px-3 py-1.5 rounded-lg border border-[#13ecc8]/10 shadow-sm">
                            <div className="w-2 h-2 rounded-full bg-[#13ecc8] animate-pulse"></div>
                            <span className="text-[10px] font-bold uppercase tracking-widest text-slate-600">
                                {isAdmin ? 'Server Health: 99.9%' : 'Shop Status: Online'}
                            </span>
                        </div>
                    </div>
                </div>

                {/* KPI Cards */}
                <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
                    {isAdmin ? (
                        <>
                            <StatCard title="Tổng doanh thu" value={`${(stats?.totalRevenue || 0).toLocaleString()}đ`} trend="+12.5%" icon="payments" color="teal" />
                            <StatCard title="Người dùng hệ thống" value={(stats?.totalUsers || 0).toLocaleString()} trend="+4.2%" icon="person_play" color="cyan" />
                            <StatCard title="Xác thực chờ duyệt" value={(stats?.pendingVerifications || 0).toString()} trend={(stats?.pendingVerifications || 0) > 0 ? "Cần xử lý" : "Đã xong"} icon="verified_user" color={(stats?.pendingVerifications || 0) > 0 ? "orange" : "teal"} />
                            <StatCard title="Sản phẩm đang bán" value={(stats?.activeListings || 0).toLocaleString()} trend="Live" icon="inventory_2" color="teal" />
                        </>
                    ) : (
                        <>
                            <StatCard title="Doanh số của tôi" value={`${(sellerStats?.totalSales || 0).toLocaleString()}đ`} trend="+18%" icon="trending_up" color="teal" />
                            <StatCard title="Sản phẩm đăng bán" value={(sellerStats?.totalListings || 0).toString()} trend="Live" icon="inventory_2" color="cyan" />
                            <StatCard title="Đơn hàng của tôi" value={(sellerStats?.pendingOrders || 0).toString()} trend="Cần xử lý" icon="local_shipping" color="orange" />
                            <StatCard title="Đánh giá Shop" value={`${sellerStats?.shopRating || 0}/5`} trend="98 feedback" icon="star" color="yellow" />
                        </>
                    )}
                </div>

                <div className="grid grid-cols-1 lg:grid-cols-3 gap-8">
                    {/* Main Chart Section */}
                    <div className="lg:col-span-2 bg-white rounded-xl border border-slate-100 p-8 shadow-sm">
                        <div className="flex justify-between items-center mb-8">
                            <div>
                                <h3 className="text-lg font-bold text-slate-800 tracking-tight">
                                    {isAdmin ? 'Giao dịch toàn hệ thống (30 ngày)' : 'Biểu đồ tăng trưởng doanh số'}
                                </h3>
                                <p className="text-xs text-slate-400 uppercase tracking-widest mt-1">Dữ liệu phân tích thời gian thực</p>
                            </div>
                        </div>
                        <div className="h-64 flex items-end gap-1 px-2 relative">
                            {stats.dailyStats && stats.dailyStats.length > 0 ? (() => {
                                const maxVal = Math.max(...stats.dailyStats.map(s => s.value), 1);
                                return stats.dailyStats.map((s, i) => {
                                    const heightPercent = (s.value / maxVal) * 100;
                                    const isLast = i === stats.dailyStats.length - 1;
                                    return (
                                        <div
                                            key={i}
                                            className={`flex-1 relative group bg-[#13ecc8]/${isLast ? '100' : '20'} rounded-t-sm hover:bg-[#13ecc8] transition-all cursor-pointer`}
                                            style={{ height: `${Math.max(heightPercent, 5)}%` }}
                                            title={`${s.date}: ${s.value} đơn hàng`}
                                        >
                                            {/* Tooltip on hover */}
                                            <div className="absolute -top-10 left-1/2 -translate-x-1/2 bg-slate-800 text-white text-[10px] font-bold px-2 py-1 rounded opacity-0 group-hover:opacity-100 transition-opacity whitespace-nowrap z-10">
                                                {s.value} đơn
                                            </div>
                                            {isLast && (
                                                <div className="absolute -top-8 left-1/2 -translate-x-1/2 bg-slate-800 text-white text-[10px] font-bold px-2 py-1 rounded">
                                                    {s.value}
                                                </div>
                                            )}
                                        </div>
                                    );
                                });
                            })() : (
                                <div className="w-full h-full flex items-center justify-center text-slate-300 text-xs italic">
                                    Đang khởi tạo dữ liệu biểu đồ...
                                </div>
                            )}
                        </div>
                    </div>

                    {/* Side Panel: Approvals for Admin, Alerts for Seller */}
                    <div className="bg-white rounded-xl border border-slate-100 p-6 shadow-sm flex flex-col">
                        <h3 className="text-lg font-bold text-slate-800 tracking-tight mb-4">
                            {isAdmin ? 'Phê duyệt sản phẩm' : 'Thông báo từ hệ thống'}
                        </h3>
                        <div className="flex-1 space-y-4">
                            {isAdmin ? (
                                <div className="space-y-4">
                                    {isLoading ? (
                                        <p className="text-xs text-slate-400 animate-pulse">Đang tải danh sách chờ...</p>
                                    ) : pendingListings.length > 0 ? (
                                        pendingListings.map((item) => (
                                            <div
                                                key={item.id}
                                                className="flex gap-4 items-center p-3 rounded-xl hover:bg-slate-50 transition-colors border border-transparent hover:border-slate-100 cursor-pointer group"
                                                onClick={() => setSelectedListing(item)}
                                            >
                                                <img src={getSafeImageUrl(item.imageUrl || item.thumbnailUrl)} onError={handleImageError} alt="" className="w-10 h-10 rounded-lg object-cover border border-slate-100" />
                                                <div className="flex-1 min-w-0">
                                                    <p className="text-sm font-bold text-slate-800 truncate group-hover:text-cyan-600 transition-colors">{item?.title}</p>
                                                    <p className="text-[10px] text-[#13ecc8] font-bold uppercase">Price: {(item?.price || 0).toLocaleString()}đ</p>
                                                </div>
                                                <div className="flex gap-1">
                                                    <button
                                                        onClick={(e) => { e.stopPropagation(); handleModerate(item.id, 'AVAILABLE'); }}
                                                        className="p-1 text-[#00cfa8] bg-[#13ecc8]/5 hover:bg-[#13ecc8]/20 rounded transition-colors"
                                                    >
                                                        <span className="material-symbols-outlined text-sm">check_circle</span>
                                                    </button>
                                                    <button
                                                        onClick={(e) => { e.stopPropagation(); handleModerate(item.id, 'REJECTED'); }}
                                                        className="p-1 text-red-500 bg-red-50 hover:bg-red-100 rounded transition-colors"
                                                    >
                                                        <span className="material-symbols-outlined text-sm">cancel</span>
                                                    </button>
                                                </div>
                                            </div>
                                        ))
                                    ) : (
                                        <div className="text-center py-8">
                                            <span className="material-symbols-outlined text-slate-200 text-4xl mb-2">inventory</span>
                                            <p className="text-xs text-slate-400 uppercase tracking-widest font-bold">Không có sản phẩm chờ duyệt</p>
                                        </div>
                                    )}
                                </div>
                            ) : (
                                <SellerNotifications stats={sellerStats} orders={sellerOrders} />
                            )}
                        </div>
                        <Link to={isAdmin ? "/admin/marketplace" : "#"} className="mt-6 w-full text-center text-[10px] font-bold uppercase tracking-widest text-cyan-600 hover:text-cyan-400 py-2 transition-colors border-t border-slate-50 pt-4">
                            {isAdmin ? 'Quản lý Marketplace' : 'Xem tất cả thông báo'}
                        </Link>
                    </div>
                </div>

                {/* Bottom Table: User Management for Admin, My Orders for Seller */}
                <div className="bg-white rounded-xl border border-slate-100 shadow-sm overflow-hidden overflow-x-auto">
                    <div className="px-8 py-6 border-b border-slate-100 flex justify-between items-center bg-slate-50/50">
                        <div>
                            <h3 className="text-lg font-bold text-slate-800 tracking-tight">
                                {isAdmin ? 'Quản lý người dùng' : 'Đơn hàng mới nhất của bạn'}
                            </h3>
                            <p className="text-xs text-slate-400 uppercase tracking-widest mt-1">
                                {isAdmin ? 'Danh sách người dùng mới đăng ký' : 'Theo dõi trạng thái các giao dịch đang diễn ra'}
                            </p>
                        </div>
                        <div className="flex gap-2">
                            <Link to="/admin/users" className="px-4 py-2 border border-primary/20 text-primary rounded-lg text-xs font-bold hover:bg-primary/5 transition-colors shadow-sm bg-white flex items-center gap-2">
                                <span className="material-symbols-outlined text-sm">visibility</span>
                                Xem tất cả
                            </Link>
                            <button className="px-4 py-2 border border-slate-200 text-slate-600 rounded-lg text-xs font-bold hover:bg-slate-50 transition-colors shadow-sm bg-white">Xuất báo cáo</button>
                        </div>
                    </div>
                    {isAdmin ? <UserTable users={users} onToggleStatus={handleToggleUserStatus} onVerify={handleVerify} /> : <SellerOrderTable orders={sellerOrders} onUpdateStatus={handleUpdateStatus} onRespondDispute={handleRespondDispute} onRefund={handleRefundOrder} onStartAiCheck={(order) => {
                        setAiOrder(order);

                        const summary = buildAiSummary(order);
                        if (summary.count > 0) {
                            setAiResultData(summary);
                            setAiStage('done');
                        } else {
                            setAiStage('init');
                            setAiResultData(emptyAiSummary);
                        }

                        setAiBatchName(`Me ${summary.batchCount + 1}`);
                        setAiVideoFile(null);
                        setAiVideoUrl('');
                        setAiVideoPublicId('');
                        setShowAiCheckModal(true);
                    }} />}
                </div>

                {isAdmin && (
                    <div className="bg-white rounded-xl border border-slate-100 shadow-sm overflow-hidden overflow-x-auto mb-10">
                        <div className="px-8 py-6 border-b border-slate-100 flex justify-between items-center bg-slate-50/50">
                            <div>
                                <h3 className="text-lg font-bold text-slate-800 tracking-tight text-orange-600">Phê duyệt nạp tiền (Ví)</h3>
                                <p className="text-xs text-slate-400 uppercase tracking-widest mt-1">Xác nhận các giao dịch nạp tiền từ người dùng và người bán</p>
                            </div>
                            <div className="flex items-center gap-2">
                                <span className="text-[10px] font-black text-orange-500 bg-orange-50 px-2 py-1 rounded animate-pulse">
                                    {pendingDeposits.length} YÊU CẦU CHỜ DUYỆT
                                </span>
                            </div>
                        </div>
                        <DepositTable deposits={pendingDeposits} onApprove={handleApproveDeposit} onReject={handleRejectDeposit} />
                    </div>
                )}

                {isAdmin && (
                    <div className="bg-white rounded-xl border border-slate-100 shadow-sm overflow-hidden overflow-x-auto mb-10">
                        <div className="px-8 py-6 border-b border-slate-100 flex justify-between items-center bg-[#f0fdfa]">
                            <div>
                                <h3 className="text-lg font-bold text-cyan-800 tracking-tight">Phê duyệt bằng chứng AI (Đơn hàng)</h3>
                                <p className="text-xs text-slate-400 uppercase tracking-widest mt-1">Xác nhận số lượng thực tế để giải ngân dòng tiền</p>
                            </div>
                            <div className="flex items-center gap-2">
                                <span className="text-[10px] font-black text-cyan-600 bg-cyan-50 px-2 py-1 rounded">
                                    {pendingOrders.length} ĐƠN HÀNG CHỜ DUYỆT
                                </span>
                            </div>
                        </div>
                        <div className="overflow-x-auto">
                            <OrderApprovalTable
                                orders={pendingOrders}
                                onApprove={handleApproveOrder}
                                onUpdateStatus={handleUpdateStatus}
                                onRefund={handleRefundOrder}
                                onApprovePayout={handleApprovePayout}
                            />
                        </div>
                    </div>
                )}

                {/* Product Detail Modal */}
                {selectedListing && (
                    <div className="fixed inset-0 z-[100] flex items-center justify-center p-4 bg-slate-900/60 backdrop-blur-sm animate-in fade-in duration-200">
                        <div className="bg-white w-full max-w-2xl rounded-3xl shadow-2xl overflow-hidden animate-in zoom-in-95 duration-200">
                            <div className="relative h-64 bg-slate-100">
                                <img src={getSafeImageUrl(selectedListing.imageUrl || selectedListing.thumbnailUrl)} onError={handleImageError} alt="" className="w-full h-full object-cover" />
                                <button
                                    onClick={() => setSelectedListing(null)}
                                    className="absolute top-4 right-4 w-10 h-10 bg-black/20 hover:bg-black/40 backdrop-blur-md rounded-full text-white flex items-center justify-center transition-all"
                                >
                                    <span className="material-symbols-outlined">close</span>
                                </button>
                                <div className="absolute bottom-0 left-0 right-0 p-6 bg-gradient-to-t from-black/80 to-transparent text-white">
                                    <h3 className="text-2xl font-black uppercase tracking-tight">{selectedListing.title}</h3>
                                    <p className="text-sm font-medium opacity-80">Đăng bởi: {selectedListing.sellerName || 'Người bán ẩn danh'}</p>
                                </div>
                            </div>
                            <div className="p-8 space-y-6">
                                <div className="grid grid-cols-3 gap-4">
                                    <div className="bg-slate-50 p-4 rounded-2xl border border-slate-100">
                                        <p className="text-[10px] font-black uppercase tracking-widest text-slate-400 mb-1">Giá bán</p>
                                        <p className="text-lg font-bold text-cyan-600">{(selectedListing?.price || 0).toLocaleString()}đ</p>
                                    </div>
                                    <div className="bg-slate-50 p-4 rounded-2xl border border-slate-100">
                                        <p className="text-[10px] font-black uppercase tracking-widest text-slate-400 mb-1">Danh mục</p>
                                        <p className="text-lg font-bold text-slate-800">{selectedListing.category || 'Hải sản'}</p>
                                    </div>
                                    <div className="bg-slate-50 p-4 rounded-2xl border border-slate-100">
                                        <p className="text-[10px] font-black uppercase tracking-widest text-slate-400 mb-1">Số lượng</p>
                                        <p className="text-lg font-bold text-slate-800">{selectedListing.quantity || 1} {selectedListing.unit || 'kg'}</p>
                                    </div>
                                </div>
                                <div>
                                    <p className="text-[10px] font-black uppercase tracking-widest text-slate-400 mb-2">Mô tả sản phẩm</p>
                                    <p className="text-sm text-slate-600 leading-relaxed bg-slate-50/50 p-4 rounded-2xl border border-slate-100/50 italic">
                                        "{selectedListing.description || 'Không có mô tả chi tiết cho sản phẩm này.'}"
                                    </p>
                                </div>
                                <div className="flex gap-4 pt-4">
                                    <button
                                        onClick={() => handleModerate(selectedListing.id, 'REJECTED')}
                                        className="flex-1 py-4 bg-red-50 text-red-600 font-black uppercase tracking-widest text-xs rounded-2xl hover:bg-red-100 transition-all active:scale-95 border border-red-100"
                                    >
                                        Từ chối đăng tải
                                    </button>
                                    <button
                                        onClick={() => handleModerate(selectedListing.id, 'AVAILABLE')}
                                        className="flex-[2] py-4 bg-[#13ecc8] text-slate-900 font-black uppercase tracking-widest text-xs rounded-2xl hover:brightness-110 shadow-lg shadow-[#13ecc8]/20 transition-all active:scale-95"
                                    >
                                        Phê duyệt ngay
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
                                                <p className="text-[9px] text-slate-500 font-mono uppercase">Don can</p>
                                                <p className="text-2xl font-black text-white font-mono">{currentAiSummary.expectedQuantity || aiOrder.finalQuantity || 0}</p>
                                            </div>
                                            <div className="bg-slate-950 p-4 rounded-2xl border border-slate-800 text-center">
                                                <p className="text-[9px] text-slate-500 font-mono uppercase">AI da dem</p>
                                                <p className="text-2xl font-black text-cyan-400 font-mono">{currentAiSummary.count}</p>
                                            </div>
                                            <div className="bg-slate-950 p-4 rounded-2xl border border-slate-800 text-center">
                                                <p className="text-[9px] text-slate-500 font-mono uppercase">Con thieu</p>
                                                <p className="text-2xl font-black text-amber-300 font-mono">{currentAiSummary.remainingQuantity}</p>
                                            </div>
                                        </div>

                                        <div className="space-y-4 max-w-xl mx-auto bg-slate-950 p-6 rounded-3xl border border-slate-800">
                                            <div>
                                                <div className="flex justify-between text-[10px] font-mono text-slate-500 uppercase mb-2">
                                                    <span>Tien do tong</span>
                                                    <span>Sai so cho phep {currentAiSummary.tolerancePercent}%</span>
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
                                            <h3 className="text-3xl font-black tracking-tight text-white uppercase">Tong Ket Dem AI Theo Me</h3>
                                        </div>

                                        <div className="grid grid-cols-1 md:grid-cols-2 gap-8 items-center bg-slate-950 p-6 rounded-3xl border border-slate-800">
                                            <div className="aspect-video rounded-2xl overflow-hidden border border-slate-800 relative group bg-slate-900 flex items-center justify-center">
                                                <img
                                                    src={currentAiSummary.imageUrl || FALLBACK_AI_IMAGE}
                                                    alt="Smart Stop Bounding Boxes"
                                                    className="w-full h-full object-cover opacity-90 group-hover:scale-105 transition-all duration-500"
                                                    onError={(e) => {
                                                        e.target.src = FALLBACK_AI_IMAGE;
                                                    }}
                                                />
                                                <div className="absolute inset-0 bg-gradient-to-t from-slate-950/80 via-transparent to-transparent"></div>
                                                <div className="absolute bottom-3 left-3 bg-cyan-500 text-slate-950 px-3 py-1 rounded-lg text-[10px] font-black font-mono uppercase tracking-widest">
                                                    {currentAiSummary.batchName} - {currentAiSummary.latestBatchCount} con
                                                </div>
                                            </div>

                                            <div className="space-y-4">
                                                <div className="bg-slate-900/80 p-4 rounded-2xl border border-slate-800">
                                                    <p className="text-[10px] text-slate-400 font-mono tracking-widest uppercase">Tong AI / so luong dat</p>
                                                    <p className="text-4xl font-black text-cyan-400 mt-1 font-mono">{currentAiSummary.count}<span className="text-lg font-bold text-slate-400">/{currentAiSummary.expectedQuantity || aiOrder.finalQuantity || 0} con</span></p>
                                                    <div className="mt-3 h-2 bg-slate-800 rounded-full overflow-hidden">
                                                        <div className="h-full bg-cyan-500 rounded-full" style={{ width: `${currentAiSummary.progressPercent}%` }}></div>
                                                    </div>
                                                </div>

                                                <div className="bg-slate-900/80 p-4 rounded-2xl border border-slate-800">
                                                    <p className="text-[10px] text-slate-400 font-mono tracking-widest uppercase">Sai so & cham chuoc</p>
                                                    <p className="text-2xl font-black text-emerald-400 mt-1 font-mono">{currentAiSummary.discrepancyPercent}% <span className="text-xs font-bold text-slate-400">/ cho phep {currentAiSummary.tolerancePercent}%</span></p>
                                                    <p className="text-[10px] text-slate-500 mt-1 font-mono">Da ghi nhan {currentAiSummary.batchCount} me thanh cong.</p>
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
                                                    <span>Danh sach me da dem</span>
                                                    <span>{currentAiSummary.count} con</span>
                                                </div>
                                                <div className="max-h-32 overflow-y-auto divide-y divide-slate-800">
                                                    {currentAiSummary.proofs.map(proof => (
                                                        <div key={proof.id || `${proof.batchIndex}-${proof.createdAt}`} className="px-4 py-3 flex items-center justify-between text-xs font-mono">
                                                            <span className="text-slate-300">{proof.batchName || `Me ${proof.batchIndex || ''}`}</span>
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
                                                    setAiBatchName(`Me ${currentAiSummary.batchCount + 1}`);
                                                    setAiVideoFile(null);
                                                    setAiVideoUrl('');
                                                    setAiVideoPublicId('');
                                                    notify.info('Ban co the chon video me tiep theo de cong don vao tong AI.');
                                                }}
                                                className="flex-1 bg-slate-800 hover:bg-slate-700 text-white py-4 rounded-2xl font-black text-xs uppercase tracking-widest active:scale-95 transition-all border border-slate-700 flex items-center justify-center gap-2 font-mono"
                                            >
                                                <span className="material-symbols-outlined text-sm">replay</span>
                                                DEM THEM ME
                                            </button>
                                            
                                            <button 
                                                onClick={handleSendResultToBuyer}
                                                className="flex-1 bg-gradient-to-r from-cyan-500 via-blue-600 to-indigo-600 text-white py-4 rounded-2xl font-black text-xs uppercase tracking-widest hover:brightness-110 active:scale-95 transition-all shadow-xl shadow-cyan-500/30 flex items-center justify-center gap-2 font-mono"
                                            >
                                                <span className="material-symbols-outlined text-sm">send</span>
                                                {currentAiSummary.isWithinTolerance ? 'GUI KET QUA CHO NGUOI MUA' : 'GUI VOI XAC NHAN CHAM CHUOC'}
                                            </button>
                                        </div>
                                    </div>
                                )}
                            </div>
                        </div>
                    </div>
                )}
            </div>
        </AdminLayout>
    );
};

// --- Sub-components ---

const StatCard = ({ title, value, trend, icon, color }) => (
    <div className="bg-white p-6 rounded-xl shadow-sm border border-slate-100 relative overflow-hidden group">
        <div className="flex justify-between items-start mb-4">
            <div>
                <p className="text-[11px] font-bold uppercase tracking-widest text-slate-400 mb-1">{title}</p>
                <h3 className="text-2xl font-bold text-slate-900">{value}</h3>
            </div>
            <div className={`bg-${color}-500/10 p-2 rounded-lg text-${color}-500`}>
                <span className="material-symbols-outlined font-icon">{icon}</span>
            </div>
        </div>
        <div className="flex items-center gap-2">
            <span className={`text-xs font-bold text-${color}-500 flex items-center`}>
                <span className="material-symbols-outlined text-sm font-bold">{trend.startsWith('+') ? 'trending_up' : 'info'}</span> {trend}
            </span>
            <span className="text-[10px] text-slate-400">cập nhật 2m ago</span>
        </div>
    </div>
);

const SellerNotifications = ({ stats, orders }) => {
    const pendingAiOrders = orders?.filter(o => o.status === 'PENDING') || [];
    return (
        <>
            {pendingAiOrders.length > 0 && (
                <div className="p-5 bg-gradient-to-r from-cyan-500/10 to-blue-600/10 border-2 border-cyan-400 rounded-2xl animate-pulse shadow-lg shadow-cyan-500/10 mb-4">
                    <div className="flex items-center gap-3 mb-2">
                        <span className="material-symbols-outlined text-cyan-500 text-2xl animate-spin font-icon">radar</span>
                        <div>
                            <p className="text-sm font-black uppercase text-cyan-600 tracking-wider">YÊU CẦU KIỂM ĐỊNH AI MỚI!</p>
                            <p className="text-[11px] text-cyan-700/80 font-bold font-mono">Đang có {pendingAiOrders.length} đơn hàng chờ đếm AI</p>
                        </div>
                    </div>
                    <p className="text-xs text-slate-600 dark:text-slate-300 leading-relaxed">Khách hàng yêu cầu kiểm đếm bằng AI trước khi chốt đơn. Hãy bấm nút <span className="font-bold text-cyan-600">"Check số lượng AI"</span> bên dưới bảng quản lý đơn hàng.</p>
                </div>
            )}
            {stats?.pendingOrders > 0 ? (
                <div className="p-4 bg-orange-50 border border-orange-100 rounded-xl animate-pulse mb-4">
                    <p className="text-xs font-bold text-orange-800 mb-1">Đơn hàng mới!</p>
                    <p className="text-[11px] text-orange-600">Bạn đang có {stats.pendingOrders} đơn hàng đang chờ xử lý và giao hàng.</p>
                </div>
            ) : (
                <div className="p-4 bg-[#13ecc8]/5 border border-[#13ecc8]/10 rounded-xl mb-4">
                    <p className="text-xs font-bold text-cyan-800 mb-1">Hệ thống ổn định</p>
                    <p className="text-[11px] text-cyan-600">Chưa có thông báo mới. Chúc bạn một ngày kinh doanh thuận lợi!</p>
                </div>
            )}
            <div className="p-4 bg-cyan-50 border border-cyan-100 rounded-xl">
                <p className="text-xs font-bold text-cyan-800 mb-1">Mẹo kinh doanh</p>
                <p className="text-[11px] text-cyan-600">Cập nhật hình ảnh sản phẩm rõ nét giúp tăng tỉ lệ chốt đơn lên 30%.</p>
            </div>
        </>
    );
};

const UserTable = ({ users, onToggleStatus, onVerify }) => (
    <table className="w-full text-left min-w-[800px]">
        <thead>
            <tr className="bg-slate-50">
                <th className="px-8 py-4 text-[10px] font-black uppercase tracking-widest text-slate-400">User Profile</th>
                <th className="px-8 py-4 text-[10px] font-black uppercase tracking-widest text-slate-400">Role</th>
                <th className="px-8 py-4 text-[10px] font-black uppercase tracking-widest text-slate-400">Verification</th>
                <th className="px-8 py-4 text-[10px] font-black uppercase tracking-widest text-slate-400">Status</th>
                <th className="px-8 py-4 text-[10px] font-black uppercase tracking-widest text-slate-400 text-right">Action</th>
            </tr>
        </thead>
        <tbody className="divide-y divide-slate-100">
            {users.length > 0 ? users.slice(0, 5).map((u) => (
                <tr key={u.id} className="hover:bg-slate-50/50 transition-colors">
                    <td className="px-8 py-4">
                        <div className="flex items-center gap-3">
                            <div className="w-8 h-8 rounded-full bg-[#13ecc8]/10 flex items-center justify-center text-[#00cfa8] font-bold text-xs uppercase">
                                {u.fullName ? u.fullName.substring(0, 2) : '??'}
                            </div>
                            <div>
                                <p className="text-sm font-bold text-slate-800">{u.fullName || 'No Name'}</p>
                                <p className="text-[11px] text-slate-400">{u.email}</p>
                            </div>
                        </div>
                    </td>
                    <td className="px-8 py-4">
                        <span className={`px-2 py-1 rounded text-[10px] font-bold uppercase tracking-widest ${u.role === 'ADMIN' ? 'bg-purple-50 text-purple-600' :
                            u.role === 'SELLER' ? 'bg-blue-50 text-blue-600' : 'bg-slate-100 text-slate-600'
                            }`}>
                            {u.role}
                        </span>
                    </td>
                    <td className="px-8 py-4">
                        <span className={`px-2 py-1 rounded text-[10px] font-bold uppercase tracking-widest ${
                            u.verificationStatus === 'VERIFIED' ? 'bg-green-50 text-green-600' :
                            u.verificationStatus === 'PENDING' ? 'bg-amber-50 text-amber-600 animate-pulse' : 'bg-slate-50 text-slate-400'
                        }`}>
                            {u.verificationStatus || 'UNVERIFIED'}
                        </span>
                    </td>
                    <td className="px-8 py-4">
                        <div className="flex items-center gap-2">
                            <div className={`w-1.5 h-1.5 rounded-full ${u.status === 'ACTIVE' ? 'bg-[#13ecc8]' : 'bg-red-500'}`}></div>
                            <span className="text-xs font-bold text-slate-600">
                                {u.status === 'ACTIVE' ? 'Active' : u.status}
                            </span>
                        </div>
                    </td>
                    <td className="px-8 py-4 text-right">
                        <div className="flex justify-end gap-2">
                            {u.verificationStatus === 'PENDING' && (
                                <>
                                    <button
                                        onClick={() => onVerify(u.id, true)}
                                        className="p-1.5 text-green-600 bg-green-50 hover:bg-green-100 rounded-lg transition-colors"
                                        title="Approve Verification"
                                    >
                                        <span className="material-symbols-outlined text-lg">verified</span>
                                    </button>
                                    <button
                                        onClick={() => onVerify(u.id, false)}
                                        className="p-1.5 text-red-600 bg-red-50 hover:bg-red-100 rounded-lg transition-colors"
                                        title="Reject Verification"
                                    >
                                        <span className="material-symbols-outlined text-lg">cancel</span>
                                    </button>
                                </>
                            )}
                            <button
                                onClick={() => onToggleStatus(u.id, u.status === 'ACTIVE')}
                                className={`p-2 rounded-lg transition-colors ${u.status === 'ACTIVE' ? 'text-red-500 hover:bg-red-50' : 'text-[#13ecc8] hover:bg-[#13ecc8]/5'}`}
                                title={u.status === 'ACTIVE' ? 'Block User' : 'Unblock User'}
                            >
                                <span className="material-symbols-outlined text-xl">
                                    {u.status === 'ACTIVE' ? 'block' : 'check_circle'}
                                </span>
                            </button>
                        </div>
                    </td>
                </tr>
            )) : (
                <tr>
                    <td colSpan="4" className="px-8 py-10 text-center text-slate-400 text-xs font-bold uppercase tracking-widest">Không có dữ liệu người dùng</td>
                </tr>
            )}
        </tbody>
    </table>
);

const SellerOrderTable = ({ orders, onUpdateStatus, onRespondDispute, onRefund, onStartAiCheck }) => (
    <table className="w-full text-left min-w-[800px]">
        <thead>
            <tr className="bg-slate-50">
                <th className="px-8 py-4 text-[10px] font-black uppercase tracking-widest text-slate-400">Đơn hàng</th>
                <th className="px-8 py-4 text-[10px] font-black uppercase tracking-widest text-slate-400">Khách hàng</th>
                <th className="px-8 py-4 text-[10px] font-black uppercase tracking-widest text-slate-400">Sản phẩm</th>
                <th className="px-8 py-4 text-[10px] font-black uppercase tracking-widest text-slate-400">Tổng tiền</th>
                <th className="px-8 py-4 text-[10px] font-black uppercase tracking-widest text-slate-400 text-right">Trạng thái</th>
            </tr>
        </thead>
        <tbody className="divide-y divide-slate-100">
            {orders.length > 0 ? orders.map((order) => (
                <tr key={order.id} className="hover:bg-slate-50/50 transition-colors">
                    <td className="px-8 py-4 text-sm font-bold">#{order.id.substring(0, 8).toUpperCase()}</td>
                    <td className="px-8 py-4 text-sm font-medium">{order.buyerName}</td>
                    <td className="px-8 py-4 text-sm text-slate-600 font-medium">{order.listingTitle}</td>
                    <td className="px-8 py-4 text-sm font-black text-cyan-600">
                        {(order.totalPrice || 0).toLocaleString()}đ
                        {order.status === 'DISPUTED' && (
                            <div className="mt-2 p-2 bg-rose-50 rounded border border-rose-100 text-[10px] font-bold text-rose-700">
                                Lý do: {order.disputeReason}
                            </div>
                        )}
                        {order.sellerResponse && (
                            <div className="mt-1 p-2 bg-blue-50 rounded border border-blue-100 text-[10px] font-bold text-blue-700">
                                Phản hồi: {order.sellerResponse}
                            </div>
                        )}
                    </td>
                    <td className="px-8 py-4 text-right">
                        {order.status === 'PENDING' ? (
                            <div className="flex flex-col items-end gap-2">
                                <span className="text-[10px] font-black text-amber-600 bg-amber-50 px-2.5 py-1 rounded-lg border border-amber-200 uppercase tracking-widest text-center inline-block">
                                    ⏳ Yêu cầu đếm AI trước
                                </span>
                                <button
                                    onClick={() => onStartAiCheck(order)}
                                    className="bg-gradient-to-r from-cyan-500 to-blue-600 text-white py-2 px-3 rounded-xl font-black text-[10px] uppercase tracking-widest hover:scale-[1.02] active:scale-95 transition-all shadow-lg shadow-cyan-500/30 animate-pulse flex items-center justify-center gap-1.5"
                                >
                                    <span className="material-symbols-outlined text-sm font-icon">memory</span>
                                    Check số lượng AI
                                </button>
                            </div>
                        ) : order.status === 'AI_VERIFIED' ? (
                            <div className="flex flex-col items-end gap-2">
                                <span className="text-[10px] font-black text-cyan-600 bg-cyan-50 px-3 py-2 rounded-xl border border-cyan-100 uppercase tracking-widest text-center block">
                                    ✓ Đã đếm AI (Chờ khách chốt)
                                </span>
                                <button
                                    onClick={() => onStartAiCheck(order)}
                                    className="bg-slate-800 hover:bg-slate-700 text-white py-1.5 px-2.5 rounded-lg border border-slate-700 text-[9px] font-black uppercase tracking-widest active:scale-95 transition-all flex items-center justify-center gap-1"
                                >
                                    <span className="material-symbols-outlined text-xs">replay</span>
                                    Đếm thêm AI
                                </button>
                            </div>
                        ) : (
                            <div className="flex flex-col items-end gap-2">
                                <select
                                    className={`bg-slate-50 border border-slate-200 rounded-lg text-[10px] font-bold uppercase p-1.5 outline-none focus:ring-1 focus:ring-cyan-500 ${order.status === 'COMPLETED' ? 'opacity-50 cursor-not-allowed' : ''}`}
                                    value={order.status}
                                    onChange={(e) => onUpdateStatus(order.id, e.target.value)}
                                    disabled={order.status === 'COMPLETED'}
                                >
                                    <option value="PENDING" disabled>Đang thương lượng</option>
                                    <option value="COUNTING_AI" disabled>Đang đếm AI</option>
                                    <option value="ESCROW_LOCKED">Đã nhận đơn</option>
                                    <option value="PREPARING">Đang chuẩn bị</option>
                                    <option value="SHIPPING">Đang giao hàng</option>
                                    <option value="DELIVERED">Xác nhận đã giao tới khách</option>
                                    <option value="READY_TO_PAYOUT">Chờ Admin duyệt chi</option>
                                    <option value="DISPUTED" disabled>Đang khiếu nại</option>
                                    <option value="CANCELLED" disabled>Đã hoàn tiền</option>
                                </select>
                                {(order.status === 'ESCROW_LOCKED' || order.status === 'PREPARING' || order.status === 'COUNTING_AI') && (
                                    <button
                                        onClick={() => onStartAiCheck(order)}
                                        className="bg-gradient-to-r from-cyan-500 to-blue-600 text-white py-1.5 px-2.5 rounded-lg font-black text-[9px] uppercase tracking-widest hover:scale-[1.02] active:scale-95 transition-all shadow-md shadow-cyan-500/20 flex items-center justify-center gap-1"
                                    >
                                        <span className="material-symbols-outlined text-xs">memory</span>
                                        Check số lượng AI
                                    </button>
                                )}
                            </div>
                        )}
                        {order.status === 'DISPUTED' && (
                            <div className="flex gap-1 mt-2 justify-end">
                                <button
                                    onClick={() => onRespondDispute(order.id)}
                                    className="px-2 py-1 bg-amber-500 text-white text-[8px] font-black uppercase rounded hover:brightness-110"
                                >
                                    Phản hồi
                                </button>
                                <button
                                    onClick={() => onRefund(order.id)}
                                    className="px-2 py-1 bg-rose-500 text-white text-[8px] font-black uppercase rounded hover:brightness-110"
                                >
                                    Hoàn tiền
                                </button>
                            </div>
                        )}
                    </td>
                </tr>
            )) : (
                <tr>
                    <td colSpan="5" className="px-8 py-10 text-center text-slate-400 text-xs font-bold uppercase tracking-widest">
                        Bạn chưa có đơn hàng nào
                    </td>
                </tr>
            )}
        </tbody>
    </table>
);

const DepositTable = ({ deposits, onApprove, onReject }) => (
    <table className="w-full text-left min-w-[800px]">
        <thead>
            <tr className="bg-slate-50">
                <th className="px-8 py-4 text-[10px] font-black uppercase tracking-widest text-slate-400">Giao dịch</th>
                <th className="px-8 py-4 text-[10px] font-black uppercase tracking-widest text-slate-400">Phương thức</th>
                <th className="px-8 py-4 text-[10px] font-black uppercase tracking-widest text-slate-400">Số tiền</th>
                <th className="px-8 py-4 text-[10px] font-black uppercase tracking-widest text-slate-400">Ngày yêu cầu</th>
                <th className="px-8 py-4 text-[10px] font-black uppercase tracking-widest text-slate-400 text-right">Thao tác</th>
            </tr>
        </thead>
        <tbody className="divide-y divide-slate-100">
            {deposits.length > 0 ? deposits.map((d) => (
                <tr key={d.id} className="hover:bg-slate-50/50 transition-colors">
                    <td className="px-8 py-4">
                        <p className="text-sm font-bold text-slate-800">#{d.id.substring(0, 8).toUpperCase()}</p>
                        <p className="text-xs font-semibold text-slate-600">{d.userName || 'Người dùng'}</p>
                        {d.userEmail && <p className="text-[10px] text-slate-400">{d.userEmail}</p>}
                        <p className="text-[10px] text-orange-500 font-bold uppercase tracking-tighter mt-0.5">NẠP TIỀN VÀO VÍ</p>
                    </td>
                    <td className="px-8 py-4">
                        <span className="text-xs font-medium text-slate-600 bg-slate-100 px-2 py-1 rounded">
                            {d.paymentMethod}
                        </span>
                    </td>
                    <td className="px-8 py-4">
                        <p className="text-sm font-black text-emerald-600">{(d.amount || 0).toLocaleString()}đ</p>
                    </td>
                    <td className="px-8 py-4 text-xs text-slate-500 font-medium">
                        {d.createdAt ? new Date(d.createdAt).toLocaleString('vi-VN') : 'N/A'}
                    </td>
                    <td className="px-8 py-4 text-right">
                        <div className="flex justify-end gap-2">
                            <button
                                onClick={() => onReject(d.id)}
                                className="px-3 py-1.5 bg-red-50 text-red-600 text-[10px] font-bold rounded-lg hover:bg-red-100 transition-colors uppercase"
                            >
                                Từ chối
                            </button>
                            <button
                                onClick={() => onApprove(d.id)}
                                className="px-3 py-1.5 bg-emerald-500 text-white text-[10px] font-bold rounded-lg hover:bg-emerald-600 transition-colors uppercase shadow-sm"
                            >
                                Duyệt ngay
                            </button>
                        </div>
                    </td>
                </tr>
            )) : (
                <tr>
                    <td colSpan="5" className="px-8 py-10 text-center text-slate-400 text-xs font-bold uppercase tracking-widest italic">
                        Không có yêu cầu nạp tiền nào đang chờ xử lý
                    </td>
                </tr>
            )}
        </tbody>
    </table>
);

const OrderApprovalTable = ({ orders, onApprove, onUpdateStatus, onRefund, onApprovePayout }) => (
    <table className="w-full text-left min-w-[800px]">
        <thead>
            <tr className="bg-slate-50">
                <th className="px-8 py-4 text-[10px] font-black uppercase tracking-widest text-slate-400">Đơn hàng</th>
                <th className="px-8 py-4 text-[10px] font-black uppercase tracking-widest text-slate-400">Mua / Bán</th>
                <th className="px-8 py-4 text-[10px] font-black uppercase tracking-widest text-slate-400">Số lượng (AI)</th>
                <th className="px-8 py-4 text-[10px] font-black uppercase tracking-widest text-slate-400">Trạng thái</th>
                <th className="px-8 py-4 text-[10px] font-black uppercase tracking-widest text-slate-400 text-right">Thao tác</th>
            </tr>
        </thead>
        <tbody className="divide-y divide-slate-100">
            {orders.length > 0 ? orders.map((o) => (
                <tr key={o.id} className="hover:bg-slate-50/50 transition-colors">
                    <td className="px-8 py-4 text-sm font-bold">#{o.id.substring(0, 8).toUpperCase()}</td>
                    <td className="px-8 py-4">
                        <p className="text-sm font-bold text-slate-800">{o.buyerName}</p>
                        <p className="text-[10px] text-slate-400">→ {o.sellerName}</p>
                    </td>
                    <td className="px-8 py-4">
                        <span className="text-sm font-black text-cyan-600">{o.finalQuantity} con</span>
                        <div className="flex items-center gap-1 text-[10px] text-emerald-500 font-bold uppercase mt-1">
                            <span className="material-symbols-outlined text-[12px]">verified</span>
                            AI Verified
                        </div>
                        {o.status === 'DISPUTED' && (
                            <div className="mt-2 p-2 bg-rose-50 rounded border border-rose-100 text-[10px] font-bold text-rose-700">
                                Lý do: {o.disputeReason}
                            </div>
                        )}
                        {o.sellerResponse && (
                            <div className="mt-1 p-2 bg-blue-50 rounded border border-blue-100 text-[10px] font-bold text-blue-700">
                                Phản hồi: {o.sellerResponse}
                            </div>
                        )}
                    </td>
                    <td className="px-8 py-4">
                        <select
                            className={`bg-white border border-slate-200 rounded-lg text-[10px] font-bold uppercase p-1 outline-none ${o.status === 'COMPLETED' ? 'opacity-50 cursor-not-allowed' : ''}`}
                            value={o.status}
                            onChange={(e) => onUpdateStatus(o.id, e.target.value)}
                            disabled={o.status === 'COMPLETED'}
                        >
                            <option value="ESCROW_LOCKED">Chờ duyệt</option>
                            <option value="PREPARING">Đang chuẩn bị</option>
                            <option value="SHIPPING">Đang giao hàng</option>
                            <option value="DELIVERED">Xác nhận đã giao tới khách</option>
                            <option value="READY_TO_PAYOUT">Chờ giải ngân (Trả tiền Seller)</option>
                            <option value="DISPUTED">Đang khiếu nại (Tranh chấp)</option>
                            <option value="CANCELLED">Đã hoàn tiền (Trả lại Buyer)</option>
                        </select>
                    </td>
                    <td className="px-8 py-4 text-right">
                        {o.status === 'ESCROW_LOCKED' ? (
                            <button
                                onClick={() => onApprove(o.id, o.finalQuantity)}
                                className="bg-cyan-500 text-white px-4 py-2 rounded-xl text-[10px] font-black uppercase tracking-widest hover:brightness-110 shadow-lg shadow-cyan-500/20 transition-all active:scale-95"
                            >
                                Duyệt số lượng
                            </button>
                        ) : o.status === 'DISPUTED' ? (
                            <div className="flex gap-2 justify-end">
                                <button
                                    onClick={() => onRefund(o.id)}
                                    className="bg-rose-500 text-white px-3 py-1.5 rounded-lg text-[9px] font-black uppercase tracking-widest hover:brightness-110"
                                >
                                    Duyệt Hoàn Tiền (90%)
                                </button>
                            </div>
                        ) : o.status === 'READY_TO_PAYOUT' ? (
                            <button
                                onClick={() => onApprovePayout(o.id)}
                                className="bg-emerald-600 text-white px-4 py-2 rounded-xl text-[10px] font-black uppercase tracking-widest hover:scale-105 shadow-xl shadow-emerald-500/40 transition-all active:scale-95 ring-2 ring-emerald-400 ring-offset-2"
                            >
                                <span className="flex items-center gap-2">
                                    <span className="material-symbols-outlined text-xs">payments</span>
                                    GIẢI NGÂN NGAY
                                </span>
                            </button>
                        ) : (
                            <span className="text-[10px] font-black text-emerald-500 bg-emerald-50 px-3 py-1.5 rounded-lg border border-emerald-100 uppercase tracking-widest">
                                Đã duyệt số lượng
                            </span>
                        )}
                    </td>
                </tr>
            )) : (
                <tr>
                    <td colSpan="5" className="px-8 py-10 text-center text-slate-400 text-xs font-bold uppercase tracking-widest">Không có đơn hàng chờ duyệt</td>
                </tr>
            )}
        </tbody>
    </table>
);

export default AdminDashboard;
