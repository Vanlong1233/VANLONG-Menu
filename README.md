# VANLONG Menu 2.0

Menu tiếng Việt cho game Roblox của bạn. Máy khách chạy một LocalScript, không cần ModuleScript, Remote hay HTTP. Không dùng loadstring trong LocalScript. Máy chủ có thể ghi đè chuyển động và thông số nhân vật. Cài đặt chỉ áp dụng trong phiên.

## Chạy trong Studio

Mở VanLong.rbxlx và nhấn Play (F5). Cảnh thử có hai mô hình TrainingDummy và hai khối đại diện vật phẩm. Trong game có sẵn, chèn VanLong.rbxmx vào StarterPlayer > StarterPlayerScripts hoặc tạo một LocalScript ở đó và dán main.lua. Chỉ cài một bản. Không chèn riêng các tệp .luau. Kéo tiêu đề để di chuyển, nhấn Shift phải hoặc nút VL để mở lại sau khi thu nhỏ. Dấu × tắt đến lần chơi tiếp theo.

## Cấu trúc và build

| Tệp | Nhiệm vụ |
|---|---|
| 01_Config.luau | Thông số, tag, phím, màu và hàm tích hợp |
| 02_Core.luau | Dịch vụ, kết nối, lưu và khôi phục thuộc tính |
| 03_Lighting.luau | Fix Lag theo lô và Full Bright |
| 04_Character.luau | Tốc độ, nhảy, yêu cầu Noclip dùng chung |
| 05_Targets.luau | Lọc tag, chọn mục tiêu, di chuyển và hồi sinh |
| 06_Players.luau | ESP, lọc đội, máu và khoảng cách |
| 07_Interface.luau | Tab, kéo thả, thanh trượt và tìm kiếm |
| 08_Runtime.luau | Nhịp cập nhật và dọn dẹp |
| build.mjs | Ghép 8 phần theo thứ tự số và tạo main.lua, VanLong.rbxlx, VanLong.rbxmx |
| test.mjs | Kiểm thử logic trong Luau với dịch vụ Roblox mô phỏng |

Chạy trong thư mục chứa source với Node.js. Lệnh build chỉ cần Node. Hai lệnh sau dùng để kiểm thử.

~~~sh
node build.mjs
npm install --no-save luau-web@1.5.1
node test.mjs
~~~

Sửa các tệp đánh số rồi build lại. Thay đổi trực tiếp ở ba tệp đầu ra sẽ mất khi build.

## Gắn mục tiêu

Trong Studio, chọn đối tượng trong Explorer, mở Properties > Tags và thêm đúng tên tag. CollectionService đọc các tag này.

- Gắn FarmableEnemy lên Model có Humanoid sống và HumanoidRootPart hoặc PrimaryPart. Tên Model là loại quái. Khi không có quái hợp lệ mang tag, menu tìm Model con trực tiếp của Workspace.Enemies.
- Gắn LootChest hoặc DevilFruit vào Part hay Model trong Workspace. Nên đặt PrimaryPart. Có thể bổ sung tag trong C.Loot. Mở lại danh sách để cập nhật loại quái mới.
- VLDecor chỉ dành cho Part trang trí và decal con. Fix Lag giản lược vật liệu ở các phần này. Nên tắt Fix Lag nếu hiệu ứng môi trường báo hiệu nguy hiểm.
- Chọn mục tiêu trước khi bật tự động. Hai chế độ loại trừ nhau. Khi tiếp cận, nhân vật được giữ tại điểm đích bằng Anchored cục bộ. Tắt chế độ để di chuyển tự do. Noclip thủ công có thể làm nhân vật rơi xuyên sàn.

## Tích hợp game

Trong 01_Config.luau, attackTarget(target) và collectLoot(item) hiện trả về hướng dẫn thao tác thủ công. Chưa gây sát thương hoặc nhận đồ. Nối hai hàm với cơ chế tương tác có sẵn của game, trả về chuỗi trạng thái. Hàm chạy mỗi C.Interval giây khi ở đích, cần xử lý giới hạn tần suất và không chờ trong hàm. Máy chủ phải xác nhận sát thương và phần thưởng. Menu không giả lập kết quả. Nếu mục tiêu vẫn còn nguyên và còn tag thì menu tiếp tục giữ vị trí.

## Kiểm tra trong Studio

- [ ] Thử Play, kéo menu, thu nhỏ, mở lại và tìm kiếm trên Device Emulator.
- [ ] Đổi tốc độ, nhảy, Reset Character rồi tắt tính năng và đối chiếu giá trị gốc.
- [ ] Chọn TrainingDummy, bật Farm. Đặt Health về 0 hoặc xóa mục tiêu và kiểm tra chuyển sang con còn sống.
- [ ] Bật Loot khi Farm chạy. Kiểm tra Farm tắt. Xóa vật phẩm như khi người khác nhặt và quan sát chuyển mục tiêu hoặc trạng thái chờ.
- [ ] Bật Noclip thủ công cùng Farm, tắt Farm trước rồi tắt Noclip. Kiểm tra CanCollide từng phần nhân vật.
- [ ] Bật tắt nhanh Fix Lag, Full Bright theo cả hai thứ tự, thêm ParticleEmitter và kiểm tra khôi phục.
- [ ] Thử hai người chơi, đổi đội, hồi sinh, thoát và tắt ESP. Kiểm tra không còn Highlight hay BillboardGui.
- [ ] Đóng khi đang di chuyển và kiểm tra Anchored, AutoRotate, ánh sáng và kết nối.

Bộ test mô phỏng không xác nhận vật lý, giao diện, mạng hay khả năng tương thích với game cụ thể trong Roblox Studio.
