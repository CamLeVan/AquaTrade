# 01 — GIT FUNDAMENTALS: KIẾN TRÚC VÀ MÔ HÌNH DỮ LIỆU NỘI BỘ CỦA GIT

> **Tài liệu Hướng dẫn Chuyên sâu về Kiến trúc Git (Git Internal Architecture Guide)**  
> **Mục tiêu:** Hiểu mô hình dữ liệu bên trong của Git (`.git/objects/`). Khi nắm vững bản chất này, các thao tác nâng cao như `reset`, `rebase`, `cherry-pick` hay xử lý xung đột (conflict) sẽ trở nên hiển nhiên và trực quan thay vì học thuộc lòng.

---

## MỤC LỤC
1. [Tổng Quan Kiến Trúc: Git là Content-Addressable Filesystem](#1-tổng-quan-kiến-trúc-git-là-content-addressable-filesystem)
2. [Hệ Thống Git Objects (.git/objects/)](#2-hệ-thống-git-objects-gitobjects)
3. [Phân Tích & Minh Chứng Thực Tế từ Dự Án](#3-phân-tích--minh-chứng-thực-tế-từ-dự-án)
4. [Giải Mã Bản Chất Các Lệnh Git Nâng Cao](#4-giải-mã-bản-chất-các-lệnh-git-nâng-cao)
5. [Tổng Kết & Quy Tắc Vàng](#5-tổng-kết--quy-tắc-vàng)

---

<a name="1-tổng-quan-kiến-trúc-git-là-content-addressable-filesystem"></a>
## 1. TỔNG QUAN KIẾN TRÚC: GIT LÀ CONTENT-ADDRESSABLE FILESYSTEM

### 1.1. Hiểu lầm phổ biến vs. Bản chất thực tế

| Tiêu chí so sánh | Hiểu lầm phổ biến (Delta-Based) | Bản chất thực tế của Git (Snapshot-Based) |
| :--- | :--- | :--- |
| **Cách lưu trữ** | Lưu các đoạn chênh lệch code (diff/patch) giữa các phiên bản đè nối tiếp lên nhau. | Đóng băng toàn bộ trạng thái dự án tại mốc commit thành một **ảnh chụp (Snapshot)**. |
| **Lệnh `git diff`** | Đọc các file patch delta có sẵn trên ổ đĩa. | Là một **phép toán đại số** tính toán sự khác biệt giữa 2 Snapshot ngay tại thời điểm gọi lệnh. |
| **Định danh dữ liệu** | Theo vị trí và đường dẫn tập tin (ví dụ: `src/index.js`). | **Content-Addressable**: Định danh mọi thứ dựa trên mã băm Hash (SHA-1/SHA-256) được tính từ chính nội dung dữ liệu. |

### 1.2. Nguyên lý Content-Addressable Storage (CAS)
* Mọi dữ liệu (từ dòng code, cấu trúc thư mục đến thông tin tác giả) khi đưa vào Git đều đi qua một hàm băm SHA-1 (40 ký tự hexadecimal).
* **Quy tắc vàng:** **Cùng nội dung $\rightarrow$ Cùng mã Hash SHA**.
* Nếu hai tập tin nằm ở 2 thư mục hoàn toàn khác nhau nhưng có **nội dung code giống hệt nhau 100%**, Git chỉ lưu **ĐÚNG 1 OBJECT DUY NHẤT** trên ổ đĩa để tối ưu dung lượng bộ nhớ.

---

<a name="2-hệ-thống-git-objects-gitobjects"></a>
## 2. HỆ THỐNG GIT OBJECTS (.git/objects/)

Toàn bộ lịch sử và dữ liệu của dự án không được lưu ở các file code bạn thấy ngoài màn hình (Working Directory), mà được nén lại bằng thuật toán **Zlib** và cất giữ trong thư mục ẩn `.git/objects/`.

```text
.git/objects/
 ├── 00/
 │   └── 147bc4ef3095b3ee74c0974e6eed8c6abf265d  <-- 1 Object nhị phân đã nén bằng Zlib
 ├── 4f/
 ├── pack/                                      <-- Thư mục chứa các Object đã được đóng gói tối ưu
 └── info/
```

Git quản lý toàn bộ hệ thống thông qua **3 loại Object chính (và 1 loại mở rộng)**:

### 2.1. Phân loại các Git Objects cốt lõi

#### 🏢 1. Blob Object (Binary Large Object)
* **Nhiệm vụ:** Lưu giữ **nội dung thuần túy** của một tập tin.
* **Đặc điểm:** 
  * Không chứa tên tập tin.
  * Không chứa đường dẫn thư mục.
  * Không chứa quyền truy cập file (read/write/executable).
  * Chỉ quan tâm duy nhất đến nội dung nhị phân của tập tin.

#### 📁 2. Tree Object (Cấu trúc thư mục)
* **Nhiệm vụ:** Đại diện cho một **thư mục (Directory)** trong hệ thống.
* **Nội dung:** Đóng vai trò như một "bảng mục lục" lưu giữ danh sách các dòng thông tin:
  $$\text{Quyền truy cập (Mode)} + \text{Loại Object (Blob/Tree)} + \text{Mã Hash SHA} + \text{Tên file/thư mục}$$

#### 📜 3. Commit Object (Mốc lịch sử dự án)
* **Nhiệm vụ:** Đại diện cho một mốc **ảnh chụp trạng thái (Snapshot)** tại một thời điểm nhất định.
* **Nội dung:**
  * Con trỏ trỏ tới `Tree` gốc của toàn bộ dự án tại thời điểm commit.
  * Con trỏ trỏ tới `Parent Commit` (commit đứng ngay trước nó).
  * Thông tin Tác giả (`Author`) & Người thực hiện commit (`Committer`).
  * Thông điệp commit (`Commit Message`).

#### 🏷️ 4. Annotated Tag Object (Nhãn phiên bản - Mở rộng)
* **Nhiệm vụ:** Đánh dấu mốc phát hành phiên bản (ví dụ: `v1.0.0`). Trỏ trực tiếp tới một Commit Object cụ thể kèm chữ ký và ghi chú release.

---

<a name="3-phân-tích--minh-chứng-thực-tế-từ-dự-án"></a>
## 3. PHÂN TÍCH & MINH CHỨNG THỰC TẾ TỪ DỰ ÁN

Dưới đây là minh chứng bóc tách dữ liệu giải mã thực tế trực tiếp từ kho mã nguồn Git của dự án `AQUATRADE_AI`.

### 3.1. Sơ đồ liên kết dữ liệu bên trong Git (Git Object Graph)

```mermaid
graph TD
    subgraph "1. Commit Object"
        C1["<b>Commit SHA:</b> 91ce112...<br/><b>Author:</b> Cam le me<br/><b>Message:</b> fix(config): update URL..."]
    end

    subgraph "2. Root Tree Object"
        T_Root["<b>Tree SHA:</b> 0cdebf4... (Thư mục gốc)<br/>-----------------------------------<br/>• README.md ➔ Blob 4ffb0f8...<br/>• flutter ➔ Tree 2b8b548..."]
    end

    subgraph "3. Sub-Tree Object"
        T_Sub["<b>Tree SHA:</b> 00147bc... (flutter/.../services)<br/>-----------------------------------<br/>• api_service.dart ➔ Blob fd21101...<br/>• cloudinary_service.dart ➔ Blob d4313bc..."]
    end

    subgraph "4. Blob Objects (Nội dung file)"
        B1["<b>Blob SHA:</b> fd21101...<br/><i>import 'package:dio/dio.dart';...</i>"]
        B2["<b>Blob SHA:</b> 4ffb0f8...<br/><i># AquaTrade AI...</i>"]
    end

    C1 -->|Trỏ tới cây gốc| T_Root
    T_Root -->|Trỏ tới file| B2
    T_Root -->|Trỏ tới thư mục con| T_Sub
    T_Sub -->|Trỏ tới file code| B1
```

---

### 3.2. Tiến trình giải mã dữ liệu thực tế (Lệnh Git Plumbing)

Khi truy vấn trực tiếp vào thư mục `.git/objects/`, ta sử dụng lệnh thấp cấp `git cat-file`:

#### Bước 1: Kiểm tra Commit Object hiện tại (`HEAD`)
```bash
$ git cat-file -p HEAD
```
**Kết quả thực tế trả về:**
```text
tree 0cdebf488f6f41a6df72faa79e2820cc3ecae7c9
parent 6856076be1922e2c14643c1bb3899dd7627869fd
author Cam le me <Camlv.23itb@vku.udn.vn> 1786515607 +0700
committer Cam le me <Camlv.23itb@vku.udn.vn> 1786515607 +0700

fix(config): update macOS AI service URL to http://172.20.10.3:8000/ai/v1/jobs
```
> **Phân tích:** Commit không chứa code, nó chỉ chứa mã băm SHA trỏ tới `Tree` gốc `0cdebf488f...`.

---

#### Bước 2: Kiểm tra Tree Object cấp thư mục
```bash
$ Get-Item .git/objects/00/147bc4ef3095b3ee74c0974e6eed8c6abf265d
```
* **Kích thước file trên đĩa:** **96 Bytes** (đã được nén Zlib).

Giải nén kiểm tra kiểu dữ liệu và nội dung:
```bash
$ git cat-file -t 00147bc4ef3095b3ee74c0974e6eed8c6abf265d
# Kết quả: tree

$ git cat-file -p 00147bc4ef3095b3ee74c0974e6eed8c6abf265d
```
**Kết quả thực tế trả về:**
```text
100644 blob fd21101b60ddf4b887e7dc9da20bddfd9d47b8f9    api_service.dart
100644 blob d4313bc4fd060ce94dd62f31c26d970c513d8506    cloudinary_service.dart
```
> **Phân tích:** `Tree` đóng vai trò bảng mục lục liên kết tên file `api_service.dart` với mã băm `Blob` `fd21101b6...`.

---

#### Bước 3: Đọc nội dung Blob Object chứa code thực sự
```bash
$ git cat-file -p fd21101b60ddf4b887e7dc9da20bddfd9d47b8f9
```
**Kết quả thực tế giải nén ra:**
```dart
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/foundation.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});
...
```
> **Phân tích:** Đoạn mã nguồn trên chính là nội dung thô được lưu trữ dưới dạng `Blob` nhị phân nén.

---

<a name="4-giải-mã-bản-chất-các-lệnh-git-nâng-cao"></a>
## 4. GIẢI MÃ BẢN CHẤT CÁC LỆNH GIT NÂNG CAO

Khi đã nắm vững bản chất kiến trúc Objects, mọi lệnh nâng cao trong Git đều trở nên trực quan và dễ hiểu:

```text
 (Commit A) ◄-- (Commit B) ◄-- (Commit C) [main] ◄-- [HEAD]
```

### 4.1. Nhánh (Branch) & Con trỏ HEAD thực chất là gì?
* **Branch:** Không phải là một thư mục riêng hay một bản sao mã nguồn độc lập. Một nhánh trong Git thực chất chỉ là **một tập tin văn bản nhỏ 41 bytes** chứa mã SHA-1 trỏ vào một Commit Object cụ thể (lưu tại `.git/refs/heads/<tên_nhánh>`).
* **HEAD:** Là con trỏ đặc biệt (lưu tại `.git/HEAD`) xác định bạn đang làm việc ở nhánh nào hoặc commit nào (ví dụ: `ref: refs/heads/main`).

### 4.2. Bản chất của `git reset`
* **`git reset --soft <commit-id>`:** Di chuyển con trỏ nhánh hiện tại (và `HEAD`) về `Commit Object` được chỉ định. Giữ nguyên trạng thái staging area và working directory.
* **`git reset --hard <commit-id>`:** Di chuyển con trỏ nhánh về `Commit Object` chỉ định, đồng thời khôi phục lại toàn bộ Cây thư mục (`Tree`) của commit đó đè lên Staging Area và Working Directory.

### 4.3. Bản chất của `git checkout` / `git switch`
* Chuyển con trỏ `HEAD` sang trỏ tới một Branch khác (hoặc Commit khác).
* Cập nhật toàn bộ file ngoài Working Directory khớp với `Tree` Object mà Commit đó nắm giữ.

### 4.4. Bản chất của `git cherry-pick <commit-id>`
* Git đọc thông tin của `Commit Object` chỉ định.
* Tính toán sự khác biệt (`diff`) giữa `Commit Object` đó và `Parent Commit` của nó.
* Áp dụng đoạn diff đó vào nhánh hiện tại và **tạo ra một Commit Object hoàn toàn mới** (mã SHA mới) trên nhánh hiện tại.

### 4.5. Bản chất của `git rebase <target-branch>`
* Git tháo rời các `Commit Objects` ở nhánh hiện tại ra khỏi nhánh cũ.
* Tìm điểm chung gần nhất (Merge Base).
* Lần lượt áp dụng lại từng đoạn diff và **tạo ra chuỗi các Commit Objects mới** (với Parent mới và mã SHA mới) trồng nối tiếp lên trên đỉnh Commit Object của nhánh target.

---

<a name="5-tổng-kết--quy-tắc-vàng"></a>
## 5. TỔNG KẾT & QUY TẮC VÀNG

```text
 ┌────────────────────────────────────────────────────────────────────────┐
 │                           QUY TẮC VÀNG GIT                             │
 ├────────────────────────────────────────────────────────────────────────┤
 │ 1. Dữ liệu Git được cấu thành từ 3 lớp: Commit ➔ Tree ➔ Blob.          │
 │ 2. Blob chỉ chứa CODE | Tree chứa MỤC LỤC | Commit chứa LỊCH SỬ.      │
 │ 3. Mọi thứ được định danh bằng mã HASH 40 ký tự và nén bằng ZLIB.      │
 │ 4. Branch và HEAD chỉ là các CON TRỎ VĂN BẢN nhẹ trỏ tới Commit SHA.   │
 └────────────────────────────────────────────────────────────────────────┘
```
