"""Generate Multi-Role User Flow Diagram and Testing/Profiling Summary Chart."""
from pathlib import Path
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch, FancyArrowPatch
import numpy as np

ASSETS = Path(r"d:\VKU_learning\HK7\MultiFlatForm\final\AQUATRADE_AI\docs\capstone-reports\assets")
NAVY = "#0F2A37"
TEAL = "#0D9488"
AQUA = "#13ECC8"
SLATE = "#0F172A"
MUTED = "#475569"


def step_box(ax, x, y, w, h, text, bg="#FFFFFF", border=TEAL, txt_color=SLATE):
    box = FancyBboxPatch(
        (x, y), w, h,
        boxstyle="round,pad=0.02,rounding_size=0.08",
        facecolor=bg, edgecolor=border, linewidth=1.3, zorder=2
    )
    ax.add_patch(box)
    ax.text(x + w / 2, y + h / 2, text, color=txt_color, fontsize=7.6,
            fontweight="bold", ha="center", va="center", zorder=3, family="DejaVu Sans")


def arr(ax, x1, y1, x2, y2, color=TEAL):
    a = FancyArrowPatch((x1, y1), (x2, y2), arrowstyle="-|>,head_length=5,head_width=3",
                        color=color, linewidth=1.3, zorder=1)
    ax.add_patch(a)


def make_user_flows():
    fig, ax = plt.subplots(figsize=(13.2, 6.2), dpi=200)
    ax.set_xlim(0, 13.2)
    ax.set_ylim(0, 6.2)
    ax.axis("off")
    fig.patch.set_facecolor("white")

    banner = FancyBboxPatch((0.2, 5.45), 12.8, 0.58, boxstyle="round,pad=0.02,rounding_size=0.08", facecolor=NAVY, edgecolor="none")
    ax.add_patch(banner)
    ax.text(0.45, 5.82, "AquaTrade AI | End-to-End User Flows by Role (Buyer • Seller • Admin)", color="white", fontsize=11.5, fontweight="bold", va="center")
    ax.text(0.45, 5.58, "Seamless Guest Discovery -> Escrow Checkout -> Multi-Batch AI Verification -> Realtime Reconciliation -> Payout", color=AQUA, fontsize=8.0, va="center")

    lanes = [
        ("BUYER / GUEST", "#0F2A37", "#F0FDFA", 3.85, [
            "1. Guest Browse\nMarket & Detail",
            "2. Login / JWT\n(AuthGate)",
            "3. Cart & Multi-Order\nEscrow Checkout",
            "4. Realtime AI\nBatch Tracking",
            "5. Reconcile (<=10%)\n& Confirm Delivery",
        ]),
        ("SELLER (HATCHERY)", "#0D9488", "#F8FAFC", 2.1, [
            "1. KYC Onboarding\n(3-Step Verify)",
            "2. Create Listing\n& Stock Manage",
            "3. Receive Order\n(ESCROW_LOCKED)",
            "4. Upload Multi-Batch\nVideos (Cloudinary)",
            "5. AI Proof SHA-256\n& Receive Payout",
        ]),
        ("ADMIN (OPERATOR)", "#334155", "#FFFBEB", 0.35, [
            "1. Approve Seller\nKYC & Listings",
            "2. Approve Wallet\nTop-Up / Withdraw",
            "3. Monitor AI\nDiscrepancies",
            "4. Resolve Disputes\n(90%/10% Policy)",
            "5. Approve Payout\n& Treasury Ledger",
        ]),
    ]

    for label, hdr_col, lane_bg, y0, steps in lanes:
        bg = FancyBboxPatch((0.2, y0), 12.8, 1.45, boxstyle="round,pad=0.02,rounding_size=0.08",
                            facecolor=lane_bg, edgecolor="#CBD5E1", linewidth=1.0, zorder=0)
        ax.add_patch(bg)
        tag = FancyBboxPatch((0.35, y0 + 0.35), 1.85, 0.75, boxstyle="round,pad=0.02,rounding_size=0.08",
                             facecolor=hdr_col, edgecolor="none", zorder=2)
        ax.add_patch(tag)
        ax.text(1.275, y0 + 0.725, label, color="white", fontsize=8.2, fontweight="bold", ha="center", va="center", zorder=3)

        x_start = 2.45
        bw = 1.85
        gap = 0.28
        for idx, st in enumerate(steps):
            x = x_start + idx * (bw + gap)
            step_box(ax, x, y0 + 0.3, bw, 0.85, st, bg="#FFFFFF", border=hdr_col)
            if idx < len(steps) - 1:
                arr(ax, x + bw, y0 + 0.725, x + bw + gap, y0 + 0.725, color=hdr_col)

    plt.tight_layout(pad=0.3)
    plt.savefig(ASSETS / "user-flows-roles.png", dpi=200, bbox_inches="tight")
    plt.close()


def make_testing_chart():
    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(11.5, 4.3), dpi=180)
    fig.patch.set_facecolor("white")

    suites = ["Core Backend\n(JUnit 5)", "Flutter App\n(flutter_test)", "AI Logic\n(Python)", "Web React\n(Jest)", "Realtime\n(STOMP)"]
    passed = [30, 13, 6, 3, 1]
    colors = [NAVY, TEAL, "#0F766E", "#14B8A6", "#334155"]

    bars = ax1.bar(suites, passed, color=colors, width=0.55)
    ax1.set_title("Automated Test Suite Results (53 / 53 PASS — 100%)", fontsize=10.5, fontweight="bold", color=NAVY)
    ax1.set_ylabel("Passed Test Cases")
    ax1.set_ylim(0, 36)
    ax1.grid(axis="y", linestyle="--", alpha=0.4)
    for b, val in zip(bars, passed):
        ax1.text(b.get_x() + b.get_width() / 2, val + 0.8, f"{val}/{val}", ha="center", va="bottom", fontsize=9, fontweight="bold", color=SLATE)

    # Subplot 2: Multi-layer quality metrics
    metrics = ["Test Pass\nRate (%)", "Acceptance\nAT01-AT10 (%)", "AI Box\nmAP@50 (%)", "AI Mask\nmAP@50 (%)", "Target UI\nFPS (58-60)"]
    vals = [100.0, 100.0, 97.15, 93.78, 98.3]
    labels_txt = ["100%", "10/10", "97.15%", "93.78%", "59 FPS"]
    bars2 = ax2.barh(metrics, vals, color=[TEAL, "#0F766E", NAVY, "#1E40AF", "#0D9488"], height=0.55)
    ax2.set_xlim(0, 115)
    ax2.set_title("System Verification & Quality Scorecard", fontsize=10.5, fontweight="bold", color=NAVY)
    ax2.set_xlabel("Score / Achievement (%)")
    ax2.grid(axis="x", linestyle="--", alpha=0.4)
    ax2.invert_yaxis()
    for b, lbl in zip(bars2, labels_txt):
        ax2.text(b.get_width() + 1.5, b.get_y() + b.get_height() / 2, lbl, va="center", fontsize=8.8, fontweight="bold", color=SLATE)

    plt.tight_layout()
    plt.savefig(ASSETS / "testing-profiling-chart.png", dpi=180, bbox_inches="tight")
    plt.close()


if __name__ == "__main__":
    make_user_flows()
    make_testing_chart()
    print("CHARTS_OK")
