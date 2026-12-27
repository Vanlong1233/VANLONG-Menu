# VANLONG Menu 3.3

## Chạy thử

Mở VanLong.rbxlx bằng Roblox Studio, bấm F5 và chọn Tự động. Bấm Chọn quái, tìm theo tên rồi chọn Hải tặc hoặc Vệ binh. Bật Auto Farm để tự đánh hoặc Auto Quest để nhận nhiệm vụ, đánh và trả nhiệm vụ. Auto Loot dùng bộ lọc trái và rương. Chọn Xong khi đã đặt bộ lọc. Ba chế độ thay thế nhau. Shift phải thu nhỏ hoặc mở lại menu.

Loot phiên chỉ đếm các lượt máy chủ đã xác nhận cho người chơi từ khi vào server, riêng rương và trái. Bộ đếm không phải số dư tài khoản. Nhân vật hồi sinh vẫn giữ số đếm. Đổi server hoặc vào lại bắt đầu từ 0.

## Cài bản Live

Chèn VanLongLive.rbxmx vào ServerScriptService của game và phát hành lại sau khi tích hợp. Gói chứa Live.server.luau và một LocalScript VanLong. Không cài thêm demo, main.lua hoặc bản Live cũ. Mặc định chỉ chủ game cá nhân được sử dụng. Với game nhóm, điền UserId được phép vào bảng admins. Không cần HTTP hoặc LoadStringEnabled.

### Nhận diện trên máy chủ

- Chế độ mặc định chỉ xử lý đối tượng được chủ game gắn tag VLManaged. Thêm tag khi cấu trúc đối tượng đã sẵn sàng. Dùng Model có Humanoid và HumanoidRootPart cho quái. Hệ thống thêm FarmableEnemy. Danh sách quét quái còn sống trong phạm vi 1.500 stud, theo dữ liệu đã tải trên máy khách.
- NPC cần thuộc tính chuỗi QuestEnemy trên Model hoặc ProximityPrompt con, kể cả khi tương tác đang ẩn. Giá trị phải trùng tên Model quái. Mỗi NPC cung cấp một loại nhiệm vụ. Máy chủ cấp tag VLQuestNPC và kiểm tra lại khi nhận hoặc trả. Khi có nhiệm vụ đang làm, hoàn thành nhiệm vụ đó trước khi đổi loại.
- Vật phẩm là Part hoặc Model có PrimaryPart. Máy chủ đọc LootType hoặc tên chứa Chest, Rương, Fruit, Trái. Nên dùng tag rõ ràng LootChest, DevilFruit khi tên đặc biệt. Không gắn VLManaged vào vật phẩm do hệ thống khác kiểm soát. Hệ thống mặc định xóa vật phẩm được nhặt, gây 20 sát thương mỗi đòn và cộng 100 xu nội bộ sau 3 mạng. Game quản lý sinh lại đối tượng.
- Tốc độ bay mặc định 155 stud/s, đi bộ mặc định 36 khi bật. Khi tắt trả về tốc độ trước đó. Script di chuyển khác vẫn có thể thay đổi tốc độ. Phối hợp qua bộ điều khiển di chuyển của game nếu có.

### Kết nối game có sẵn

Đặt BindableFunction GameAction làm con của VanLongLive. Gán OnInvoke từ mã máy chủ. Hệ thống hỗ trợ quét thêm đối tượng trực tiếp trong Workspace.Enemies, Workspace.Loot, Workspace.QuestNPCs khi có GameAction. Cũng có thể gắn các tag mục tiêu rõ ràng mà không cần VLManaged. Cần cung cấp QuestEnemy. Không tự truy cập logic nhiệm vụ riêng của game.

GameAction nhận player, action, target, enemyName. Máy chủ kiểm tra quyền, khoảng cách và tag trước khi gọi. Trong callback kiểm tra quyền nhận, chống trùng, xác nhận sát thương và trao vật phẩm theo hệ thống của game. Trả về thông báo dạng chuỗi và giá trị boolean thứ hai bằng true chỉ khi Loot thực sự được trao. Không dùng true khi thất bại. Hit cập nhật máu Humanoid và VLKills. Quest cập nhật thuộc tính người chơi VLQuestEnemy và VLProgress (nil trước khi nhận, 0–3 khi làm, nil sau khi trả). Với tích hợp cũ Open và Eat, xác nhận quyền sử dụng trên máy chủ. Giao diện 3.3 không gửi hai thao tác này.

## Mã nguồn

01_Config đến 08_Runtime là tám phần của LocalScript. Dùng Node.js chạy node build.mjs để tạo main.lua, VanLong.rbxmx (client), VanLongLive.rbxmx (gói Live) và VanLong.rbxlx (demo Studio dùng Arena.server.luau). Chạy npm install --no-save luau-web@1.5.1 rồi node test.mjs để thử mô phỏng. Luôn thử trong place riêng trước khi phát hành.

Bản 3.3 đã thử trong Studio với hai loại quái và hai NPC, cả tương tác ẩn có QuestEnemy, chọn trái và rương theo tên, và trả nhiệm vụ. Chưa xác nhận tương thích với hệ thống riêng của Blox Long.
