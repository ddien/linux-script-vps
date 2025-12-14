#!/bin/bash

# ==============================================================================
# PHẦN CẤU HÌNH (USER CONFIGURATION)
# ==============================================================================

# 1. Thư mục gốc chứa các website (thường là /home)
SOURCE_DIR="/home"

# 2. Tên thư mục tạm để gom các file zip trước khi upload
TEMP_BACKUP_FOLDER="backup_staging_files"

# 3. Đường dẫn đích trên Google Drive (Rclone Remote)
RCLONE_DEST="gdrive_nddien2:01.WORK-PROJECT/3.BackupVPS"

# 4. Danh sách các folder website cần backup
WEBSITES=(
  "trankimhuyen.net"
  "trankimhuyen.com"
  "irdnewtech.vn"
  "go.dienn.net"
  "demo.dienn.net"
  "thulinh.net"
  "daotaotkh.com"
  "form.dienn.net"
  "khoahoc.thulinh.net"
  "daotao.dienn.net"
  "donhang.tkh.io.vn"
  "4f.dienn.net"
  "shop.thulinh.net"
  "tkh.io.vn"
)

# ==============================================================================
# BẮT ĐẦU XỬ LÝ (KHÔNG CẦN SỬA DƯỚI ĐÂY)
# ==============================================================================

# Màu sắc cho log dễ nhìn
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${YELLOW}=== KHOI DONG TIEN TRINH BACKUP ===${NC}"

# 1. Di chuyển đến thư mục nguồn và tạo thư mục gom nhóm
cd "$SOURCE_DIR" || exit
mkdir -p "$TEMP_BACKUP_FOLDER"

# Xóa các file zip cũ trong folder gom nhóm (nếu có) để tránh upload trùng
rm -f "$TEMP_BACKUP_FOLDER"/*.zip

echo -e "${GREEN}-> Da chuan bi xong thu muc tam: $TEMP_BACKUP_FOLDER${NC}"

# ------------------------------------------------------------------------------
# BƯỚC 1: ZIP TỪNG WEBSITE
# ------------------------------------------------------------------------------
echo -e "${YELLOW}--- [BUOC 1/3] BAT DAU NEN DU LIEU ---${NC}"

for web in "${WEBSITES[@]}"; do
  if [ -d "$web" ]; then
    echo -n "Dang nen: $web ... "
    
    # Xóa file zip cũ nếu tồn tại ở root
    rm -f "${web}.zip"
    
    # Lệnh zip: -r (đệ quy), -q (im lặng), exclude các folder rác
    zip -r -q "${web}.zip" "$web" -x "*.git*" "*/cache/*" "*/node_modules/*" "*/error_log"
    
    if [ -f "${web}.zip" ]; then
        echo -e "${GREEN}[OK]${NC}"
    else
        echo -e "${RED}[LOI - KHONG TAO DUOC FILE]${NC}"
    fi
  else
    echo -e "${RED}[BO QUA - KHONG TIM THAY THU MUC: $web]${NC}"
  fi
done

# ------------------------------------------------------------------------------
# BƯỚC 2: GOM FILE VAO FOLDER CHUNG
# ------------------------------------------------------------------------------
echo -e "${YELLOW}--- [BUOC 2/3] GOM FILE VAO THU MUC CHUNG ---${NC}"

# Di chuyển tất cả file zip vào thư mục tạm
mv *.zip "$TEMP_BACKUP_FOLDER"/ 2>/dev/null

# Đếm số lượng file đã nén được
count=$(ls "$TEMP_BACKUP_FOLDER"/*.zip 2>/dev/null | wc -l)
echo -e "Tong so file da nen thanh cong: ${GREEN}$count${NC}"

if [ "$count" -eq 0 ]; then
    echo -e "${RED}!!! Khong co file nao duoc nen. Dung chuong trinh.${NC}"
    exit 1
fi

# ------------------------------------------------------------------------------
# BƯỚC 3: UPLOAD LEN GOOGLE DRIVE
# ------------------------------------------------------------------------------
echo -e "${YELLOW}--- [BUOC 3/3] UPLOAD LEN GOOGLE DRIVE ---${NC}"

# Upload cả folder tạm lên folder đích trên Drive
# Dùng --transfers=4 để upload 4 file cùng lúc cho nhanh
rclone copy "$TEMP_BACKUP_FOLDER" "$RCLONE_DEST" --progress --transfers=4

if [ $? -eq 0 ]; then
    echo -e "${GREEN}=== UPLOAD THANH CONG! ===${NC}"
    
    # Dọn dẹp sau khi xong
    echo -e "${YELLOW}Dang don dep file tam tren VPS...${NC}"
    rm -rf "$TEMP_BACKUP_FOLDER"
    echo -e "${GREEN}Da xoa folder tam. Hoan tat 100%.${NC}"
else
    echo -e "${RED}!!! LOI TRONG QUA TRINH UPLOAD !!!${NC}"
    echo "Giua lai folder $TEMP_BACKUP_FOLDER de kiem tra."
fi
