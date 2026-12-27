# VANLONG Menu 3.2

## Game đã đăng trên Roblox

Chèn **VanLongLive.rbxmx** vào ServerScriptService của game và phát hành phiên bản đã thay đổi. Model gồm Script VanLongLive và LocalScript VanLong bên trong. Không cài thêm bản demo hoặc LocalScript thứ hai. Khi chơi bằng Roblox Player, máy chủ cấp menu cho chủ game cá nhân. Với game nhóm, thêm UserId của quản trị viên vào bảng admins trong Script. Không cần bật HTTP hay LoadStringEnabled.

Bản Live không tạo bản đồ hay NPC. Gắn tag bằng Properties > Tags trên từng đối tượng. Nhân vật địch là Model có Humanoid và HumanoidRootPart. Với rương, trái và NPC có thể dùng Part hoặc Model có PrimaryPart.

| Tag mục tiêu | Chức năng |
|---|---|
| FarmableEnemy | Quái có thể đánh |
| VLQuestNPC | NPC nhận và trả nhiệm vụ |
| LootChest | Rương |
| DevilFruit | Trái |

**Tích hợp mặc định** — Chỉ thêm tag VLManaged cho từng đối tượng muốn giao cho hệ thống này quản lý. Hệ thống trừ 20 HP mỗi đòn, tiêu thụ vật phẩm bằng Destroy, cộng vào túi riêng trong phiên, thưởng 100 xu cho 3 quái đúng tên. Chọn loại quái trước khi bật Auto Quest. Game tự quản lý hồi sinh quái và sinh vật phẩm. Không gắn VLManaged lên nội dung đã có hệ thống thưởng riêng.

**Dùng kinh tế và nhiệm vụ sẵn có** — Tạo BindableFunction tên GameAction dưới Script VanLongLive và kết nối OnInvoke từ mã máy chủ của game. Hàm nhận player, action, target, enemyName và có thể trả về thông báo dạng chuỗi. Máy chủ kiểm tra quyền, khoảng cách và tag trước khi gọi. Các action gồm Hit, Loot, Quest, Open, Eat. Với hai action cuối target là nil. Mã game tự xác nhận mục tiêu, kiểm tra nhiệm vụ, chống nhận trùng, trao thưởng và đồng bộ các thuộc tính VLProgress (nil khi chưa nhận, 0–3 khi đang làm), VLQuestEnemy, VLCoins, VLLoot, VLLootChest, VLDevilFruit, VLKills. Khi có GameAction, logic mặc định nhường toàn bộ thao tác cho mã game. Điều chỉnh cách lọc mục tiêu và khoảng cách theo thiết kế game. Các quyền di chuyển của game vẫn áp dụng.

## Bản demo Studio riêng


## Auto Loot và túi đồ

Vào Tự động, chọn LootChest (rương vàng) và/hoặc DevilFruit (trái hồi máu), bấm Xong rồi bật Auto Loot. Có thể đến gần vật phẩm và dùng nút Nhặt. Máy chủ kiểm tra khoảng cách tối đa 6 stud, chỉ trao một lần cho mỗi vật phẩm. Hai rương và hai trái xuất hiện lại sau 10 giây. Tab Túi đồ cho phép mở mỗi rương lấy 25 xu hoặc dùng một trái hồi tối đa 30 HP. Khi đầy máu, trái được giữ lại. Túi tồn tại qua hồi sinh và hết khi rời phiên.

## Khu thử trong Roblox Studio

Mở VanLong.rbxlx và nhấn F5. Trong tab Tự động, chọn Vệ binh rồi bật Auto Farm, hoặc bật Auto Quest trực tiếp. Auto Quest tự đến NPC, nhận nhiệm vụ hạ 3 Vệ binh, quay về lấy 100 xu rồi lặp lại. Chọn LootChest và DevilFruit trước khi bật Auto Loot. Mỗi lần chỉ chạy một trong ba chế độ. Xu và tiến độ chỉ tồn tại trong phiên.

Khi dùng với place trống khác, cài VanLong.rbxmx vào StarterPlayer > StarterPlayerScripts và tạo Script VLArena trong ServerScriptService với nội dung Arena.server.luau. Cần nền ngang Y=0 quanh điểm gốc. Khu thử chỉ sinh ra khi Play trong Studio. Script máy chủ quản lý quái, tầm đánh 8 stud, thời gian hồi sinh, vật phẩm, nhiệm vụ và xác nhận từng thao tác qua VLTrainingAction. Chỉ main.lua sẽ không tạo ra hệ thống chiến đấu. Không dùng loadstring trong LocalScript.

Bay bằng AlignPosition và AlignOrientation ở tốc độ đặt 115 stud/s, độ cao đặt 15 stud trên tâm quái. Đổi Rate, Side và Above ở 01_Config.luau. Tầm đánh của người chơi trong khu thử là 22 stud. Đặt độ cao lớn hơn tầm này sẽ không đánh được. Thử nghiệm dành cho bản đồ mở, không xử lý tìm đường trong nhà.

Kéo tiêu đề để di chuyển, nhấn Shift phải hoặc nút VL để mở lại sau khi thu nhỏ. Dấu × tắt đến lần chơi tiếp theo.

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
- Chọn mục tiêu trước khi bật tự động. Ba chế độ loại trừ nhau. AlignPosition giữ vị trí khi tới đích. Tắt chế độ để di chuyển tự do. Noclip thủ công có thể làm nhân vật rơi xuyên sàn.

## Kiểm tra trong Studio

- [ ] Thử Play, kéo menu, thu nhỏ, mở lại và tìm kiếm trên Device Emulator.
- [ ] Đổi tốc độ, nhảy, Reset Character rồi tắt tính năng và đối chiếu giá trị gốc.
- [ ] Chọn Vệ binh, bật Farm. Đặt Health về 0 hoặc xóa mục tiêu và kiểm tra chuyển sang con còn sống.
- [ ] Bật Loot khi Farm chạy. Kiểm tra Farm tắt. Xóa vật phẩm như khi người khác nhặt và quan sát chuyển mục tiêu hoặc trạng thái chờ.
- [ ] Bật Noclip thủ công cùng Farm, tắt Farm trước rồi tắt Noclip. Kiểm tra CanCollide từng phần nhân vật.
- [ ] Bật tắt nhanh Fix Lag, Full Bright theo cả hai thứ tự, thêm ParticleEmitter và kiểm tra khôi phục.
- [ ] Thử hai người chơi, đổi đội, hồi sinh, thoát và tắt ESP. Kiểm tra không còn Highlight hay BillboardGui.
- [ ] Đóng khi đang di chuyển và kiểm tra Anchored, AutoRotate, ánh sáng và kết nối.

Bộ test mô phỏng không xác nhận vật lý, giao diện, mạng hay khả năng tương thích với game cụ thể trong Roblox Studio.
