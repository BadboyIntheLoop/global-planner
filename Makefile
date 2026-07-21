# =====================================================================
#  Build slide giải thích thuật toán Global Planner
#
#    make            biên dịch slide.pdf (tự trích hình nếu chưa có)
#    make figures    chỉ trích hình từ PDF luận văn
#    make view       biên dịch rồi mở slide.pdf
#    make clean      xoá file tạm của LaTeX
#    make distclean  xoá cả slide.pdf và figures/
#    make deps       cài các gói TeX Live cần thiết (cần sudo)
#
#  Đổi đường dẫn luận văn:  make THESIS=/duong/dan/khac.pdf
# =====================================================================

TEX       := xelatex
TEXFLAGS  := -interaction=nonstopmode -halt-on-error
DOC       := slide
THESIS    ?= $(HOME)/Downloads/2016-Risk-based_Pathfinding_for_Drones.pdf

# Một hình bất kỳ làm mốc đại diện cho cả thư mục figures/.
FIGSTAMP  := figures/fig3-2.png

# Đuôi file tạm LaTeX/beamer sinh ra.
AUXEXT    := aux log nav out snm toc vrb fls fdb_latexmk

.PHONY: all figures view clean distclean deps

all: $(DOC).pdf

# Chạy xelatex hai lượt: lượt đầu sinh .toc, lượt sau mới đúng mục lục.
# Nếu lượt nào lỗi, in ra phần log liên quan rồi dừng.
$(DOC).pdf: $(DOC).tex $(FIGSTAMP)
	@command -v $(TEX) >/dev/null || { \
	  echo "Không tìm thấy $(TEX). Chạy 'make deps' để cài."; exit 1; }
	@echo "==> Biên dịch lượt 1/2"
	@$(TEX) $(TEXFLAGS) $(DOC).tex >/dev/null || { \
	  echo "--- Lỗi biên dịch ---"; grep -A5 '^!' $(DOC).log | head -40; exit 1; }
	@echo "==> Biên dịch lượt 2/2"
	@$(TEX) $(TEXFLAGS) $(DOC).tex >/dev/null || { \
	  echo "--- Lỗi biên dịch ---"; grep -A5 '^!' $(DOC).log | head -40; exit 1; }
	@echo "==> Xong: $(DOC).pdf ($$(pdfinfo $(DOC).pdf 2>/dev/null | awk '/^Pages/{print $$2}') trang)"
	@miss=$$(grep -ci 'Missing character' $(DOC).log || true); \
	 if [ "$$miss" -gt 0 ]; then \
	   echo "CẢNH BÁO: $$miss ký tự thiếu glyph — chữ có thể bị rơi mất trong PDF."; \
	   echo "          Kiểm tra font mono/sans có phủ tiếng Việt không."; \
	 fi

figures: $(FIGSTAMP)

$(FIGSTAMP): extract_figures.sh
	@command -v pdftoppm >/dev/null || { \
	  echo "Không tìm thấy pdftoppm (gói poppler-utils)."; exit 1; }
	@test -f "$(THESIS)" || { \
	  echo "Không tìm thấy PDF luận văn: $(THESIS)"; \
	  echo "Chỉ định bằng: make THESIS=/duong/dan/toi/luanvan.pdf"; exit 1; }
	@./extract_figures.sh "$(THESIS)"

view: $(DOC).pdf
	@xdg-open $(DOC).pdf >/dev/null 2>&1 &

clean:
	@rm -f $(addprefix $(DOC).,$(AUXEXT))
	@echo "Đã xoá file tạm LaTeX."

# Xoá cả sản phẩm build. figures/ tái tạo được bằng 'make figures'.
distclean: clean
	@rm -f $(DOC).pdf
	@rm -rf figures
	@echo "Đã xoá slide.pdf và figures/."

deps:
	sudo apt-get install -y texlive-xetex texlive-latex-recommended \
	  texlive-latex-extra texlive-pictures texlive-fonts-recommended \
	  fonts-dejavu poppler-utils
