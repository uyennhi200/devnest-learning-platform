(function () {
	function renderCategories() {
	  const data = Array.isArray(window.allCategories) ? window.allCategories : [];
	  const grid = document.getElementById('categoryGrid');
	  if (!grid) return;
	  grid.innerHTML = '';
	  data.forEach(category => {
	    const col = document.createElement('div');
	    col.className = 'col-lg-3 col-md-6 col-sm-6';
	    col.innerHTML = `
	      <a href="/list?cateId=${category.id}" class="category-item">
	        ${category.tenDanhMuc}
	      </a>`;
	    grid.appendChild(col);
	  });
	}

	// Cập nhật hàm openPanel để có animation
	function openPanel() {
	  console.log("openPanel clicked");
	  document.querySelectorAll('.dropdown-menu.show').forEach(m => {
	    m.classList.remove('show');
	    m.previousElementSibling?.setAttribute('aria-expanded', 'false');
	  });
	  const panel = document.getElementById('categoryPanel');
	  if (!panel) return;
	  renderCategories();
	  panel.style.display = 'block';
	  // Thêm class để animation
	  setTimeout(() => {
	    panel.classList.add('show');
	  }, 10);
	}

	// Cập nhật hàm closePanel
	function closePanel() {
	  const panel = document.getElementById('categoryPanel');
	  if (!panel) return;
	  panel.classList.remove('show');
	  setTimeout(() => {
	    panel.style.display = 'none';
	  }, 300);
	}
  // Gắn sự kiện theo class (hỗ trợ nhiều nút “Xem thêm…” trên trang)
  document.addEventListener('click', function (e) {
    const toggle = e.target.closest('.js-toggle-categories');
    if (toggle) {
      e.preventDefault();
      openPanel();
    }
    const closeBtn = e.target.closest('.js-close-categories');
    if (closeBtn) {
      e.preventDefault();
      closePanel();
    }
  });

  // Đóng bằng phím ESC
  document.addEventListener('keydown', function (e) {
    if (e.key === 'Escape') closePanel();
  });

  // (Tuỳ chọn) Export để chỗ khác còn gọi được
  window.openCategoryPanel = openPanel;
  window.closeCategoryPanel = closePanel;
})();


  document.addEventListener("DOMContentLoaded", function () {
	  const searchInput = document.getElementById("searchInput");

	  // Kiểm tra xem ô nhập có tồn tại không
	  if (searchInput) {
	    // Submit tìm kiếm khi nhấn Enter
	    searchInput.addEventListener("keypress", function (e) {
	      if (e.key === "Enter") {
	        console.log("Search submitted:", searchInput.value); // Kiểm tra giá trị
	        window.location.href = "/search?q=" + encodeURIComponent(searchInput.value);
	      }
	    });
	  } else {
	    console.error("Search input not found!"); // Thông báo lỗi nếu ô nhập không tồn tại
	  }
	});
/**
 * 
 */