"""Generate publication-grade vector-crisp diagrams for AquaTrade AI Capstone Reports."""
from pathlib import Path
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch, FancyArrowPatch

ASSETS = Path(r"d:\VKU_learning\HK7\MultiFlatForm\final\AQUATRADE_AI\docs\capstone-reports\assets")
ASSETS.mkdir(parents=True, exist_ok=True)

NAVY = "#0F2A37"
TEAL = "#0D9488"
AQUA = "#13ECC8"
LIGHT_BG = "#F0FDFA"
CARD_BG = "#FFFFFF"
BORDER = "#94A3B8"
SLATE = "#0F172A"
MUTED = "#475569"


def draw_box(ax, x, y, w, h, title, lines, header_color=NAVY, bg=CARD_BG, border=TEAL):
    # Main card
    box = FancyBboxPatch(
        (x, y), w, h,
        boxstyle="round,pad=0.02,rounding_size=0.08",
        facecolor=bg, edgecolor=border, linewidth=1.4, zorder=2
    )
    ax.add_patch(box)
    # Header bar
    hh = min(0.32, h * 0.28)
    hdr = FancyBboxPatch(
        (x, y + h - hh), w, hh,
        boxstyle="round,pad=0.02,rounding_size=0.06",
        facecolor=header_color, edgecolor=header_color, linewidth=1.0, zorder=3
    )
    ax.add_patch(hdr)
    ax.text(
        x + w / 2, y + h - hh / 2, title,
        color="white", fontsize=8.5, fontweight="bold",
        ha="center", va="center", zorder=4, family="DejaVu Sans"
    )
    body_top = y + h - hh - 0.12
    step = (h - hh - 0.16) / max(1, len(lines))
    for i, line in enumerate(lines):
        ax.text(
            x + 0.1, body_top - i * step, line,
            color=SLATE, fontsize=6.9, ha="left", va="top", zorder=4, family="DejaVu Sans"
        )


def arrow(ax, x1, y1, x2, y2, label="", color=TEAL, rad=0.0):
    arr = FancyArrowPatch(
        (x1, y1), (x2, y2),
        arrowstyle="-|>,head_length=5,head_width=3",
        connectionstyle=f"arc3,rad={rad}",
        color=color, linewidth=1.3, zorder=1
    )
    ax.add_patch(arr)
    if label:
        mx, my = (x1 + x2) / 2, (y1 + y2) / 2
        ax.text(
            mx, my + 0.08, label,
            color=NAVY, fontsize=6.8, fontweight="bold",
            ha="center", va="center",
            bbox=dict(boxstyle="round,pad=0.15", facecolor="white", edgecolor="none", alpha=0.85),
            zorder=5
        )


def make_full_erd():
    fig, ax = plt.subplots(figsize=(14, 8.8), dpi=200)
    ax.set_xlim(0, 14)
    ax.set_ylim(0, 8.8)
    ax.axis("off")
    fig.patch.set_facecolor("white")

    # Banner
    banner = FancyBboxPatch((0.2, 8.05), 13.6, 0.58, boxstyle="round,pad=0.02,rounding_size=0.08", facecolor=NAVY, edgecolor="none")
    ax.add_patch(banner)
    ax.text(0.45, 8.42, "AquaTrade AI | Full Entity-Relationship Diagram (PostgreSQL — 12 Entities)", color="white", fontsize=12, fontweight="bold", va="center")
    ax.text(0.45, 8.17, "UUID Primary Keys • BigDecimal(15,2) Monetary Precision • @Version Optimistic Locking • App-Layer & Row Isolation", color=AQUA, fontsize=8.2, va="center")

    # Row 1 (y=5.6..7.7)
    draw_box(ax, 0.3, 5.6, 3.0, 2.15, "users", [
        "PK id: UUID",
        "UK email: VARCHAR",
        "   password_hash: VARCHAR (BCrypt)",
        "   role: ENUM (BUYER/SELLER/ADMIN)",
        "   status: ENUM (ACTIVE/BANNED)",
        "   wallet_balance: DECIMAL(15,2)",
        "   @Version version: BIGINT",
    ], header_color=NAVY)

    draw_box(ax, 4.1, 5.6, 3.1, 2.15, "listings", [
        "PK id: UUID",
        "FK seller_id -> users.id",
        "   species, category, province",
        "   price_per_fish: DECIMAL(15,2)",
        "   estimated_qty / available_qty: INT",
        "   status: ENUM (PENDING/ACTIVE/SOLD)",
        "   @Version version: BIGINT",
    ], header_color=TEAL)

    draw_box(ax, 7.9, 6.2, 2.7, 1.55, "listing_images", [
        "PK id: UUID",
        "FK listing_id -> listings.id",
        "   image_url: VARCHAR",
        "   is_thumbnail: BOOLEAN",
    ], header_color="#0F766E")

    draw_box(ax, 11.1, 6.2, 2.6, 1.55, "refresh_tokens", [
        "PK id: UUID",
        "FK user_id -> users.id",
        "UK token: VARCHAR (UUID)",
        "   expiry_date: TIMESTAMP",
    ], header_color="#334155")

    # Row 2 (y=2.85..5.1)
    draw_box(ax, 0.3, 2.85, 3.0, 2.1, "transactions", [
        "PK id: UUID",
        "FK user_id -> users.id",
        "FK order_id -> orders.id (null)",
        "   amount / post_balance: DECIMAL",
        "   type: TOP_UP/ESCROW/PAYOUT...",
        "   status: PENDING/COMPLETED",
    ], header_color="#0F766E")

    draw_box(ax, 4.1, 2.85, 3.1, 2.1, "orders", [
        "PK id: UUID",
        "FK buyer_id -> users.id",
        "FK listing_id -> listings.id",
        "   unit_price_at_purchase: DECIMAL",
        "   final_quantity: INT | total_price",
        "   status: ENUM (13 states)",
        "   @Version version: BIGINT",
    ], header_color=NAVY)

    draw_box(ax, 7.9, 2.85, 2.9, 2.1, "digital_proofs", [
        "PK id: UUID",
        "FK order_id -> orders.id",
        "   proof_role: SELLER / BUYER",
        "   batch_index / batch_name",
        "   video_url / ai_image_url",
        "   ai_fish_count | health_score",
        "   proof_hash (SHA-256) | status",
    ], header_color=TEAL)

    draw_box(ax, 11.2, 3.15, 2.5, 1.8, "disputes", [
        "PK id: UUID",
        "FK order_id -> orders.id",
        "FK complainer_id -> users.id",
        "   status / resolution_note",
        "   @Version version: BIGINT",
    ], header_color="#B45309")

    # Row 3 (y=0.35..2.25)
    draw_box(ax, 0.3, 0.4, 3.0, 1.85, "system_treasury", [
        "PK id: BIGINT (singleton=1)",
        "   total_revenue: DECIMAL(15,2)",
        "   updated_at: TIMESTAMP",
        "   (AI fee + Platform commission)",
    ], header_color="#334155")

    draw_box(ax, 4.1, 0.4, 3.1, 1.85, "chat_messages", [
        "PK id: UUID",
        "FK order_id -> orders.id",
        "FK sender_id -> users.id",
        "   content | message_type",
        "   offer_price | offer_status",
    ], header_color="#0F766E")

    draw_box(ax, 7.9, 0.4, 2.9, 1.85, "reviews", [
        "PK id: UUID",
        "FK order_id -> orders.id",
        "FK reviewer_id -> users.id",
        "   rating: INT (1..5)",
        "   comment: TEXT",
    ], header_color="#334155")

    draw_box(ax, 11.2, 0.4, 2.5, 1.85, "cms_posts", [
        "PK id: UUID",
        "FK author_id -> users.id",
        "   title | category | status",
        "   featured_image_url",
        "   view_count: INT",
    ], header_color="#334155")

    # Relationships
    arrow(ax, 3.3, 6.7, 4.1, 6.7, "1:N seller")
    arrow(ax, 7.2, 6.95, 7.9, 6.95, "1:N")
    arrow(ax, 1.8, 5.6, 1.8, 4.95, "1:N")
    arrow(ax, 3.3, 5.8, 4.1, 4.4, "1:N buyer")
    arrow(ax, 5.65, 5.6, 5.65, 4.95, "1:N")
    arrow(ax, 4.1, 3.9, 3.3, 3.9, "1:N")
    arrow(ax, 7.2, 3.9, 7.9, 3.9, "1:N")
    arrow(ax, 7.2, 4.5, 11.2, 4.5, "1:N", rad=-0.12)
    arrow(ax, 5.65, 2.85, 5.65, 2.25, "1:N")
    arrow(ax, 7.0, 2.85, 8.6, 2.25, "1:1")
    arrow(ax, 3.3, 7.5, 11.1, 7.5, "1:N", rad=-0.08, color=MUTED)
    arrow(ax, 1.8, 2.85, 1.8, 2.25, "ledger", color=MUTED)

    plt.tight_layout(pad=0.3)
    plt.savefig(ASSETS / "domain-erd-full.png", dpi=200, bbox_inches="tight")
    plt.close()


def make_clean_arch():
    fig, ax = plt.subplots(figsize=(12, 6.2), dpi=200)
    ax.set_xlim(0, 12)
    ax.set_ylim(0, 6.2)
    ax.axis("off")
    fig.patch.set_facecolor("white")

    banner = FancyBboxPatch((0.2, 5.45), 11.6, 0.58, boxstyle="round,pad=0.02,rounding_size=0.08", facecolor=NAVY, edgecolor="none")
    ax.add_patch(banner)
    ax.text(0.45, 5.82, "AquaTrade AI | Flutter Clean Architecture (3 Layers + Offline-First Engine)", color="white", fontsize=11.5, fontweight="bold", va="center")
    ax.text(0.45, 5.57, "Strict Unidirectional Dependency Flow: Presentation -> Domain -> Data", color=AQUA, fontsize=8.2, va="center")

    draw_box(ax, 0.3, 3.55, 11.4, 1.65, "1. PRESENTATION LAYER (UI Screens, Widgets, GoRouter & Provider State)", [
        "• Features (13 modules): auth, market, cart, checkout, orders, ai_scan, chat, wallet, seller_onboarding, admin, account, dashboard, shell",
        "• State Management: 10 ChangeNotifier Providers (AuthProvider, ListingProvider, OrderProvider, CartProvider, WalletProvider, ChatProvider...)",
        "• Navigation & UX: GoRouter StatefulShellRoute (4 tabs), AuthGateView for Guest Mode, Offline Banner & Loading/Empty/Error States",
    ], header_color=NAVY, bg="#F8FAFC")

    draw_box(ax, 0.3, 1.85, 11.4, 1.45, "2. DOMAIN LAYER (Business Entities, Use Cases & Repository Contracts)", [
        "• Domain Entities: User, Listing, Order, DigitalProof, Transaction, CartItem, ChatMessage",
        "• Core Use Cases: CheckoutCartUseCase, StartAiVerificationUseCase, ConfirmReconciliationUseCase, SyncOfflineQueueUseCase",
        "• Repository Interfaces: IListingRepository, IOrderRepository, ICartRepository, IWalletRepository, IAuthRepository",
    ], header_color=TEAL, bg=LIGHT_BG)

    draw_box(ax, 0.3, 0.2, 5.5, 1.4, "3A. DATA LAYER — REMOTE DATA SOURCE", [
        "• Dio ApiService + JWT/Refresh Token Interceptor Queue",
        "• Signed Direct Upload to Cloudinary (Video / Image)",
        "• STOMP WebSocket Client (Realtime Order & Chat Events)",
    ], header_color="#0F766E", bg="#FFFFFF")

    draw_box(ax, 6.2, 0.2, 5.5, 1.4, "3B. DATA LAYER — LOCAL & OFFLINE SYNC", [
        "• SQLite (sqflite + FFI): listings, orders (userId), posts",
        "• Outbox Write Queue + Auto Background Sync on Reconnect",
        "• Conflict Resolution: Last-Write-Wins (Timestamp) & Server Auth",
    ], header_color="#0F766E", bg="#FFFFFF")

    arrow(ax, 6.0, 3.55, 6.0, 3.30, "")
    arrow(ax, 3.0, 1.85, 3.0, 1.60, "")
    arrow(ax, 9.0, 1.85, 9.0, 1.60, "")

    plt.tight_layout(pad=0.3)
    plt.savefig(ASSETS / "clean-architecture-3layer.png", dpi=200, bbox_inches="tight")
    plt.close()


def make_offline_sync():
    fig, ax = plt.subplots(figsize=(12, 4.8), dpi=200)
    ax.set_xlim(0, 12)
    ax.set_ylim(0, 4.8)
    ax.axis("off")
    fig.patch.set_facecolor("white")

    banner = FancyBboxPatch((0.2, 4.1), 11.6, 0.55, boxstyle="round,pad=0.02,rounding_size=0.08", facecolor=NAVY, edgecolor="none")
    ax.add_patch(banner)
    ax.text(0.45, 4.44, "AquaTrade AI | Offline-First Synchronization & Conflict Resolution Engine", color="white", fontsize=11.2, fontweight="bold", va="center")
    ax.text(0.45, 4.21, "SQLite Local Cache + Outbox Queue + Auto-Reconnect Sync + Last-Write-Wins (LWW) / Server-Authoritative Money", color=AQUA, fontsize=8.0, va="center")

    draw_box(ax, 0.3, 2.2, 3.3, 1.6, "1. User Action (Flutter UI)", [
        "• Read: Listings / Orders / Posts",
        "• Non-financial Write: Favorite,",
        "  Cart Update, Draft Notes",
        "• Financial Write: Checkout /",
        "  Payout (Requires Online Server)",
    ], header_color=NAVY)

    draw_box(ax, 4.35, 2.2, 3.3, 1.6, "2. SQLite Local Engine", [
        "• Read-through Cache (listings,",
        "  orders scoped by userId, posts)",
        "• Offline Outbox Table (sync_queue)",
        "  stores payload + clientTimestamp",
        "• FlutterSecureStorage (JWT)",
    ], header_color=TEAL, bg=LIGHT_BG)

    draw_box(ax, 8.4, 2.2, 3.3, 1.6, "3. Background Sync & API", [
        "• Connectivity Listener triggers",
        "  automatic queue flush on online",
        "• Exponential backoff retry",
        "• REST Reconciliation after",
        "  STOMP reconnect",
    ], header_color="#0F766E")

    draw_box(ax, 0.3, 0.25, 11.4, 1.5, "4. Conflict Resolution Policy (Dual-Tier Strategy)", [
        "• Tier 1 — Non-Financial User Data (Cart items, Favorites, UI Preferences): Last-Write-Wins (LWW) based on UTC Timestamp Priority.",
        "• Tier 2 — Financial & Inventory Data (Wallet Balance, Escrow Lock, Listing Stock, Order Status): Strict Server-Authoritative + @Version Optimistic Locking",
        "  + Idempotency Key. Offline mutations on wallet/escrow are safely rejected with clear UI guidance to prevent double-spend.",
    ], header_color="#334155", bg="#F8FAFC")

    arrow(ax, 3.6, 3.0, 4.35, 3.0, "Offline / Cache")
    arrow(ax, 7.65, 3.0, 8.4, 3.0, "Auto-Sync")
    arrow(ax, 6.0, 2.2, 6.0, 1.75, "Resolve")

    plt.tight_layout(pad=0.3)
    plt.savefig(ASSETS / "offline-sync-architecture.png", dpi=200, bbox_inches="tight")
    plt.close()


if __name__ == "__main__":
    make_full_erd()
    make_clean_arch()
    make_offline_sync()
    print("GENERATED_DIAGRAMS_OK")
