#!/usr/bin/env bash
# Trích các hình dùng trong slide.tex từ PDF luận văn gốc.
#
#   Risk-based Pathfinding for Drones — Vilhjalmur Vilhjalmsson, ETH Zürich, 05/2016
#
# Mọi hình đều được render cả trang ở 300 dpi rồi cắt theo khung, thay vì dùng
# `pdfimages`: nhiều biểu đồ ở chương 6 có nhãn trục là text vector do LaTeX vẽ
# chồng lên ảnh raster, trích ảnh nhúng sẽ mất phần nhãn đó.
#
# Toạ độ cắt tính theo pixel ở 300 dpi (trang A4 = 2480 x 3508).
# Số trang là trang PDF; quy đổi: trang PDF = trang in trong luận văn + 6.
#
# Dùng: ./extract_figures.sh [đường-dẫn-tới-pdf]

set -euo pipefail

PDF="${1:-$HOME/Downloads/2016-Risk-based_Pathfinding_for_Drones.pdf}"
OUT="$(dirname "$0")/figures"

if [[ ! -f "$PDF" ]]; then
  echo "Không tìm thấy PDF luận văn: $PDF" >&2
  echo "Dùng: $0 [đường-dẫn-tới-pdf]" >&2
  exit 1
fi

mkdir -p "$OUT"

# crop <tên> <trang> <x> <y> <rộng> <cao>
crop() {
  local name="$1" page="$2" x="$3" y="$4" w="$5" h="$6"
  pdftoppm -png -r 300 -f "$page" -l "$page" \
           -x "$x" -y "$y" -W "$w" -H "$h" \
           "$PDF" "$OUT/$name"
  # pdftoppm gắn hậu tố số trang; bỏ đi cho tên gọn.
  mv "$OUT/$name"-*.png "$OUT/$name.png"
  echo "  $name.png  (trang $page)"
}

echo "Đang trích hình vào $OUT ..."

# --- Chương 3: Tìm đường -------------------------------------------------
crop fig3-2   15  375   525  1300   500   # Dijkstra vs Best-First vs A*
crop fig3-4   19  700   600  1075  1025   # Đồ thị trọng số (l, r) — "best path"
crop fig3-6   26  555   504  1560   945   # Chặn trên/dưới của xác suất thất bại
crop fig3-7   26  555  1668  1560  1035   # Sai khác thực tế khi tối ưu R_P vs R_E
crop fig3-10  29  425  2440  1400   375   # Canadian Traveller Problem
crop fig3-12  32  810   480  1110   630   # Phản ví dụ: độ mượt không cộng được
crop fig3-13  32  555  1350  1590   960   # Biến đổi đồ thị G -> G'
crop fig3-15  35  485  1325  1325   640   # Bidirectional search

# --- Chương 4: Môi trường mô phỏng ---------------------------------------
crop fig4-2   39  710   525   950   860   # Octree
crop fig4-3   40  525  1025  1600   425   # Kiến trúc hệ thống ROS

# --- Chương 5: Cài đặt ---------------------------------------------------
crop fig5-1   43  375  1310  1750   790   # Height prior
crop fig5-2   44  850  2250   975   600   # Heuristic độ mượt

# --- Chương 6: Kết quả ---------------------------------------------------
crop fig6-1a  48  710   675  1225   840   # Thế giới thử nghiệm
crop fig6-1b  48  710  1590  1225   875   # OctoMap của thế giới đó
crop fig6-2a  50  890   500   875   550   # Thời gian bay
crop fig6-2b  50  890  1130   875   550   # Năng lượng
crop fig6-2c  50  890  1755   875   550   # Tỉ lệ thất bại
crop fig6-2d  50  890  2380   875   550   # Tổng chi phí
crop fig6-3   51  375   500  1725   890   # Độ cao bay theo khoảng cách
crop fig6-5a  53  640   570   985   350   # Quỹ đạo: Risk
crop fig6-5b  53  640  1045   985   350   # Quỹ đạo: Prior
crop fig6-5c  53  640  1520   985   350   # Quỹ đạo: Smooth
crop fig6-5d  53  640  1985   985   350   # Quỹ đạo: phi công người
crop fig6-8a  56  710   850  1250   740   # Chi phí theo alpha
crop fig6-8b  56  640  1690  1325   675   # Số vòng lặp theo alpha
crop fig6-9   57  510   525  1450   665   # Risk heuristic tại "knee"

echo "Xong: $(ls -1 "$OUT"/*.png | wc -l) hình."
