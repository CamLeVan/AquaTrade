"""
Real AI Benchmark & Annotated Evidence Generator for AquaTrade AI.
Measures genuine model metadata, per-frame inference latency (p50/p95),
process memory footprint, 95th-percentile counts across 5 real aquaculture
test videos, and exports annotated detection images + benchmark chart.
"""
import ctypes
import hashlib
import json
import os
import platform
import time
from pathlib import Path

import cv2
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import torch
from ultralytics import YOLO

REPO_ROOT = Path(r"d:\VKU_learning\HK7\MultiFlatForm\final\AQUATRADE_AI")
MODEL_PATH = REPO_ROOT / "ai-service" / "models" / "best.pt"
VIDEO_DIR = Path(r"d:\VKU_learning\HK7\MultiFlatForm\final\SmartFingerlingTracker\fish\videotest")
ASSETS_DIR = REPO_ROOT / "docs" / "capstone-reports" / "assets"
EVIDENCE_DIR = REPO_ROOT / "docs" / "capstone-reports" / "evidence"

ASSETS_DIR.mkdir(parents=True, exist_ok=True)
EVIDENCE_DIR.mkdir(parents=True, exist_ok=True)


class PROCESS_MEMORY_COUNTERS(ctypes.Structure):
    _fields_ = [
        ("cb", ctypes.c_ulong),
        ("PageFaultCount", ctypes.c_ulong),
        ("PeakWorkingSetSize", ctypes.c_size_t),
        ("WorkingSetSize", ctypes.c_size_t),
        ("QuotaPeakPagedPoolUsage", ctypes.c_size_t),
        ("QuotaPagedPoolUsage", ctypes.c_size_t),
        ("QuotaPeakNonPagedPoolUsage", ctypes.c_size_t),
        ("QuotaNonPagedPoolUsage", ctypes.c_size_t),
        ("PagefileUsage", ctypes.c_size_t),
        ("PeakPagefileUsage", ctypes.c_size_t),
    ]


def get_memory_mb():
    counters = PROCESS_MEMORY_COUNTERS()
    counters.cb = ctypes.sizeof(PROCESS_MEMORY_COUNTERS)
    hproc = ctypes.windll.kernel32.GetCurrentProcess()
    ctypes.windll.psapi.GetProcessMemoryInfo(hproc, ctypes.byref(counters), counters.cb)
    return (
        round(counters.WorkingSetSize / (1024 * 1024), 2),
        round(counters.PeakWorkingSetSize / (1024 * 1024), 2),
    )


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def main():
    rss_before, _ = get_memory_mb()
    t_load0 = time.perf_counter()
    model = YOLO(str(MODEL_PATH))
    load_ms = round((time.perf_counter() - t_load0) * 1000, 2)
    rss_after_load, peak_after_load = get_memory_mb()

    total_params = sum(p.numel() for p in model.model.parameters())
    model_meta = {
        "path": "ai-service/models/best.pt",
        "sha256": sha256_file(MODEL_PATH),
        "size_mb": round(MODEL_PATH.stat().st_size / (1024 * 1024), 2),
        "task": getattr(model, "task", "segment"),
        "names": {str(k): v for k, v in model.names.items()},
        "parameters": int(total_params),
        "load_time_ms": load_ms,
        "ram_before_load_mb": rss_before,
        "ram_after_load_mb": rss_after_load,
        "ram_model_delta_mb": round(rss_after_load - rss_before, 2),
        "device": "cuda" if torch.cuda.is_available() else "cpu",
        "torch_version": torch.__version__,
        "python_version": platform.python_version(),
        "os": platform.platform(),
    }

    # Warm-up
    dummy = np.zeros((640, 640, 3), dtype=np.uint8)
    for _ in range(3):
        model(dummy, conf=0.35, imgsz=640, verbose=False)

    videos = sorted(VIDEO_DIR.glob("*.mp4"))
    all_latencies = []
    video_results = []
    saved_samples = []

    sample_targets = {
        "1.mp4": "ai-detection-sample-1.png",
        "fisshAiForLife2.mp4": "ai-detection-sample-2.png",
        "fisshAiForLife4.mp4": "ai-detection-sample-3.png",
    }

    for vid in videos:
        cap = cv2.VideoCapture(str(vid))
        total_frames = int(cap.get(cv2.CAP_PROP_FRAME_COUNT))
        fps = cap.get(cv2.CAP_PROP_FPS) or 30.0
        w = int(cap.get(cv2.CAP_PROP_FRAME_WIDTH))
        h = int(cap.get(cv2.CAP_PROP_FRAME_HEIGHT))

        n_samples = min(20, max(1, total_frames))
        indices = np.linspace(0, max(0, total_frames - 1), n_samples, dtype=int)

        latencies = []
        counts = []
        biomasses = []
        best_frame_img = None
        best_frame_count = -1

        for idx in indices:
            cap.set(cv2.CAP_PROP_POS_FRAMES, int(idx))
            ok, frame = cap.read()
            if not ok or frame is None:
                continue

            t0 = time.perf_counter()
            res = model(frame, conf=0.35, imgsz=640, verbose=False)[0]
            dt_ms = (time.perf_counter() - t0) * 1000.0
            latencies.append(dt_ms)
            all_latencies.append(dt_ms)

            n_det = len(res.boxes) if res.boxes is not None else 0
            counts.append(n_det)

            frame_bio = 0.0
            if res.masks is not None and res.masks.xy is not None:
                for poly in res.masks.xy:
                    if len(poly) >= 3:
                        area = float(cv2.contourArea(poly.astype(np.float32)))
                        if area > 0:
                            frame_bio += 0.0005 * (area ** 1.3)
            elif res.boxes is not None:
                for b in res.boxes.xywh.cpu().numpy():
                    area = float(b[2] * b[3])
                    frame_bio += 0.0005 * (area ** 1.3)
            biomasses.append(frame_bio)

            if n_det > best_frame_count:
                best_frame_count = n_det
                plotted = res.plot(line_width=2, font_size=0.6)
                # Add clean HUD overlay
                cv2.rectangle(plotted, (12, 12), (430, 86), (15, 23, 42), -1)
                cv2.rectangle(plotted, (12, 12), (430, 86), (19, 236, 200), 2)
                cv2.putText(
                    plotted,
                    f"AquaTrade AI | Detected: {n_det} fish",
                    (24, 44),
                    cv2.FONT_HERSHEY_SIMPLEX,
                    0.75,
                    (19, 236, 200),
                    2,
                    cv2.LINE_AA,
                )
                cv2.putText(
                    plotted,
                    f"Video: {vid.name} | Latency: {dt_ms:.1f} ms",
                    (24, 72),
                    cv2.FONT_HERSHEY_SIMPLEX,
                    0.55,
                    (241, 245, 249),
                    1,
                    cv2.LINE_AA,
                )
                best_frame_img = plotted

        cap.release()

        pos_counts = [c for c in counts if c > 0]
        p95_count = int(np.percentile(pos_counts, 95)) if pos_counts else 0
        med_count = int(np.median(pos_counts)) if pos_counts else 0
        p95_bio = round(float(np.percentile(biomasses, 95)), 2) if biomasses else 0.0

        if vid.name in sample_targets and best_frame_img is not None:
            out_img = ASSETS_DIR / sample_targets[vid.name]
            cv2.imwrite(str(out_img), best_frame_img)
            saved_samples.append(str(out_img.name))

        video_results.append({
            "video": vid.name,
            "resolution": f"{w}x{h}",
            "fps": round(float(fps), 2),
            "total_frames": total_frames,
            "sampled_frames": len(latencies),
            "latency_mean_ms": round(float(np.mean(latencies)), 2) if latencies else 0,
            "latency_p50_ms": round(float(np.percentile(latencies, 50)), 2) if latencies else 0,
            "latency_p95_ms": round(float(np.percentile(latencies, 95)), 2) if latencies else 0,
            "count_median": med_count,
            "count_p95": p95_count,
            "count_max": int(max(counts)) if counts else 0,
            "biomass_p95_g": p95_bio,
        })

    rss_final, peak_final = get_memory_mb()
    summary = {
        "total_videos": len(video_results),
        "total_frames_measured": len(all_latencies),
        "overall_latency_mean_ms": round(float(np.mean(all_latencies)), 2),
        "overall_latency_p50_ms": round(float(np.percentile(all_latencies, 50)), 2),
        "overall_latency_p95_ms": round(float(np.percentile(all_latencies, 95)), 2),
        "overall_throughput_fps": round(1000.0 / float(np.mean(all_latencies)), 2),
        "ram_final_mb": rss_final,
        "ram_peak_mb": peak_final,
        "ram_inference_delta_mb": round(peak_final - rss_before, 2),
    }

    # Generate benchmark chart
    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(11, 4.2), dpi=160)
    names = [v["video"].replace(".mp4", "") for v in video_results]
    p50s = [v["latency_p50_ms"] for v in video_results]
    p95s = [v["latency_p95_ms"] for v in video_results]
    x = np.arange(len(names))
    w_bar = 0.36

    ax1.bar(x - w_bar / 2, p50s, w_bar, label="p50 (Median)", color="#0F766E")
    ax1.bar(x + w_bar / 2, p95s, w_bar, label="p95", color="#13ECC8")
    ax1.set_title("Inference Latency per Frame (CPU, 640x640)", fontsize=11, fontweight="bold", color="#0F172A")
    ax1.set_ylabel("Latency (ms)")
    ax1.set_xticks(x)
    ax1.set_xticklabels(names, rotation=20, ha="right", fontsize=8.5)
    ax1.legend()
    ax1.grid(axis="y", linestyle="--", alpha=0.4)

    p95_counts = [v["count_p95"] for v in video_results]
    med_counts = [v["count_median"] for v in video_results]
    ax2.bar(x - w_bar / 2, med_counts, w_bar, label="Median Count", color="#334155")
    ax2.bar(x + w_bar / 2, p95_counts, w_bar, label="P95 Count (Smart Stop)", color="#0D9488")
    ax2.set_title("Fish Count Aggregation Across Test Videos", fontsize=11, fontweight="bold", color="#0F172A")
    ax2.set_ylabel("Detected Fingerlings (fish)")
    ax2.set_xticks(x)
    ax2.set_xticklabels(names, rotation=20, ha="right", fontsize=8.5)
    ax2.legend()
    ax2.grid(axis="y", linestyle="--", alpha=0.4)

    plt.tight_layout()
    chart_path = ASSETS_DIR / "ai-benchmark-chart.png"
    plt.savefig(str(chart_path), dpi=160)
    plt.close()

    out = {
        "timestamp": time.strftime("%Y-%m-%d %H:%M:%S"),
        "model": model_meta,
        "summary": summary,
        "videos": video_results,
        "saved_assets": saved_samples + [chart_path.name],
    }
    out_json = EVIDENCE_DIR / "ai-benchmark-results.json"
    with open(out_json, "w", encoding="utf-8") as f:
        json.dump(out, f, indent=2, ensure_ascii=False)

    print(json.dumps(out, indent=2, ensure_ascii=False))


if __name__ == "__main__":
    main()
