// Issue Lifecycle Plugin JavaScript
// Bu dosya sayfa etkileşimlerini, sıralama, filtreleme ve grafik görselleştirmelerini yönetir

(function() {
  'use strict';

  // Chart.js kütüphanesini kontrol et
  // Chart.js açık kaynak bir grafik kütüphanesidir (MIT lisansı)
  // CDN üzerinden yüklenir, bu yüzden sayfa yüklendikten sonra kontrol edilir
  function checkChartJs() {
    if (typeof Chart === 'undefined') {
      console.error('Chart.js kütüphanesi yüklenmemiş. Lütfen Chart.js\'i yükleyin.');
      return false;
    }
    return true;
  }

  // Global değişkenler
  let currentSortColumn = 'issue_id';
  let currentSortDirection = 'asc';
  let currentCategoryFilter = '';
  let currentUserFilter = '';

  // Sayfa yüklendiğinde çalışacak fonksiyonlar
  document.addEventListener('DOMContentLoaded', function() {
    // Chart.js yüklenene kadar bekle (maksimum 5 saniye)
    let chartJsCheckCount = 0;
    const maxChecks = 50; // 50 * 100ms = 5 saniye
    
    function waitForChartJs() {
      if (checkChartJs() || chartJsCheckCount >= maxChecks) {
        // Chart.js yüklendi veya maksimum bekleme süresi doldu
        // Tablo ve filtreleme Chart.js'e bağlı değil, hemen başlatılabilir
        initializeTable();
        initializeFilters();
        initializeDetailsPanel();
        // Grafikleri başlat (Chart.js yüklüyse çalışacak)
        initializeCharts();
      } else {
        chartJsCheckCount++;
        setTimeout(waitForChartJs, 100);
      }
    }
    
    // Chart.js kontrolü yapmadan önce tablo ve filtrelemeyi başlat
    initializeTable();
    initializeFilters();
    initializeDetailsPanel();
    
    // Grafikler için Chart.js'i bekle
    waitForChartJs();
  });

  // Tablo sıralama işlevselliğini başlat
  function initializeTable() {
    const sortableHeaders = document.querySelectorAll('.issue-lifecycle-table th.sortable');
    
    sortableHeaders.forEach(function(header) {
      header.addEventListener('click', function() {
        const column = this.getAttribute('data-sort');
        
        // Sıralama yönünü değiştir
        if (currentSortColumn === column) {
          currentSortDirection = currentSortDirection === 'asc' ? 'desc' : 'asc';
        } else {
          currentSortColumn = column;
          currentSortDirection = 'asc';
        }
        
        // Sıralama göstergelerini güncelle
        updateSortIndicators();
        
        // Tabloyu sırala
        sortTable();
      });
    });
  }

  // Sıralama göstergelerini güncelle
  function updateSortIndicators() {
    const headers = document.querySelectorAll('.issue-lifecycle-table th');
    headers.forEach(function(header) {
      header.classList.remove('sort-asc', 'sort-desc');
    });
    
    const activeHeader = document.querySelector(`th[data-sort="${currentSortColumn}"]`);
    if (activeHeader) {
      activeHeader.classList.add('sort-' + currentSortDirection);
    }
  }

  // Tabloyu sırala
  function sortTable() {
    const tbody = document.getElementById('issues-tbody');
    const rows = Array.from(tbody.querySelectorAll('tr'));
    
    rows.sort(function(a, b) {
      let aVal, bVal;
      
      // Sıralama kolonuna göre değerleri al
      if (currentSortColumn === 'issue_id') {
        aVal = parseInt(a.getAttribute('data-issue-id'));
        bVal = parseInt(b.getAttribute('data-issue-id'));
      } else if (currentSortColumn === 'category_name') {
        aVal = a.cells[2].textContent.trim();
        bVal = b.cells[2].textContent.trim();
      } else if (currentSortColumn === 'total_time') {
        aVal = parseFloat(a.cells[3].textContent) || 0;
        bVal = parseFloat(b.cells[3].textContent) || 0;
      } else if (currentSortColumn === 'user_name') {
        aVal = a.cells[4].textContent.trim();
        bVal = b.cells[4].textContent.trim();
      } else {
        aVal = a.cells[0].textContent.trim();
        bVal = b.cells[0].textContent.trim();
      }
      
      // Sıralama
      let result;
      if (typeof aVal === 'number') {
        result = aVal - bVal;
      } else {
        result = aVal.localeCompare(bVal);
      }
      
      return currentSortDirection === 'asc' ? result : -result;
    });
    
    // Sıralanmış satırları tekrar ekle
    rows.forEach(function(row) {
      tbody.appendChild(row);
    });
  }

  // Filtreleme işlevselliğini başlat
  function initializeFilters() {
    const applyButton = document.getElementById('apply-filters');
    const resetButton = document.getElementById('reset-filters');
    
    if (applyButton) {
      applyButton.addEventListener('click', function() {
        applyFilters();
      });
    }
    
    if (resetButton) {
      resetButton.addEventListener('click', function() {
        resetFilters();
      });
    }
  }

  // Filtreleri uygula
  function applyFilters() {
    currentCategoryFilter = document.getElementById('category-filter').value;
    currentUserFilter = document.getElementById('user-filter').value;
    
    const rows = document.querySelectorAll('#issues-tbody tr');
    
    rows.forEach(function(row) {
      let show = true;
      
      // Kategori filtresi
      if (currentCategoryFilter && row.getAttribute('data-category-id') !== currentCategoryFilter) {
        show = false;
      }
      
      // Kullanıcı filtresi
      if (currentUserFilter && row.getAttribute('data-user-id') !== currentUserFilter) {
        show = false;
      }
      
      row.style.display = show ? '' : 'none';
    });
  }

  // Filtreleri sıfırla
  function resetFilters() {
    document.getElementById('category-filter').value = '';
    document.getElementById('user-filter').value = '';
    currentCategoryFilter = '';
    currentUserFilter = '';
    
    const rows = document.querySelectorAll('#issues-tbody tr');
    rows.forEach(function(row) {
      row.style.display = '';
    });
  }

  // Grafikleri başlat
  function initializeCharts() {
    if (!window.issueLifecycleData) {
      return;
    }
    
    // Chart.js'in yüklendiğini kontrol et
    if (!checkChartJs()) {
      // Chart.js yüklenmemişse, biraz bekleyip tekrar dene
      setTimeout(function() {
        if (checkChartJs()) {
          createCategoryChart();
          createUserChart();
        }
      }, 500);
      return;
    }
    
    // Kategori grafiğini oluştur
    createCategoryChart();
    
    // Kullanıcı grafiğini oluştur
    createUserChart();
  }

  // Kategori grafiğini oluştur
  function createCategoryChart() {
    if (!checkChartJs()) {
      return;
    }
    
    const ctx = document.getElementById('category-chart');
    if (!ctx || !window.issueLifecycleData.categoryTotals) {
      return;
    }
    
    const data = window.issueLifecycleData.categoryTotals;
    const labels = data.map(function(item) {
      return item.category_name || 'Kategori Yok';
    });
    const values = data.map(function(item) {
      return item.total_time_hours || 0;
    });
    
    new Chart(ctx, {
      type: 'bar',
      data: {
        labels: labels,
        datasets: [{
          label: 'Toplam Zaman (Saat)',
          data: values,
          backgroundColor: generateColors(data.length),
          borderColor: generateColors(data.length, 0.8),
          borderWidth: 1
        }]
      },
      options: {
        responsive: true,
        maintainAspectRatio: true,
        scales: {
          y: {
            beginAtZero: true,
            title: {
              display: true,
              text: 'Saat'
            }
          }
        },
        plugins: {
          legend: {
            display: false
          },
          tooltip: {
            callbacks: {
              label: function(context) {
                return context.parsed.y.toFixed(2) + ' saat';
              }
            }
          }
        }
      }
    });
  }

  // Kullanıcı grafiğini oluştur
  function createUserChart() {
    if (!checkChartJs()) {
      return;
    }
    
    const ctx = document.getElementById('user-chart');
    if (!ctx || !window.issueLifecycleData.userTotals) {
      return;
    }
    
    const data = window.issueLifecycleData.userTotals;
    const labels = data.map(function(item) {
      return item.user_name || 'Kullanıcı Yok';
    });
    const values = data.map(function(item) {
      return item.total_time_hours || 0;
    });
    
    new Chart(ctx, {
      type: 'pie',
      data: {
        labels: labels,
        datasets: [{
          data: values,
          backgroundColor: generateColors(data.length),
          borderColor: '#fff',
          borderWidth: 2
        }]
      },
      options: {
        responsive: true,
        maintainAspectRatio: true,
        plugins: {
          legend: {
            position: 'right'
          },
          tooltip: {
            callbacks: {
              label: function(context) {
                const label = context.label || '';
                const value = context.parsed || 0;
                const total = context.dataset.data.reduce(function(a, b) { return a + b; }, 0);
                const percentage = total > 0 ? ((value / total) * 100).toFixed(1) : 0;
                return label + ': ' + value.toFixed(2) + ' saat (' + percentage + '%)';
              }
            }
          }
        }
      }
    });
  }

  // Detay panelini başlat
  function initializeDetailsPanel() {
    const showDetailsButtons = document.querySelectorAll('.show-details');
    const closePanelButton = document.getElementById('close-panel');
    const panel = document.getElementById('issue-details-panel');
    
    // Detay butonlarına tıklama olayı ekle
    showDetailsButtons.forEach(function(button) {
      button.addEventListener('click', function() {
        const issueId = this.getAttribute('data-issue-id');
        showIssueDetails(issueId);
      });
    });
    
    // Panel kapatma butonu
    if (closePanelButton) {
      closePanelButton.addEventListener('click', function() {
        closeDetailsPanel();
      });
    }
    
    // Panel dışına tıklanınca kapat
    if (panel) {
      panel.addEventListener('click', function(e) {
        if (e.target === panel) {
          closeDetailsPanel();
        }
      });
    }
  }

  // İş detaylarını göster
  function showIssueDetails(issueId) {
    const panel = document.getElementById('issue-details-panel');
    const loadingIndicator = document.getElementById('panel-loading');
    const contentArea = document.getElementById('panel-content-area');
    const chartContainer = document.getElementById('issue-details-chart-container');
    const tableContainer = document.getElementById('issue-details-table-container');
    
    // Panel'i aç
    panel.classList.add('open');
    
    // Yükleniyor göstergesini göster
    loadingIndicator.style.display = 'block';
    contentArea.style.display = 'none';
    
    // AJAX ile detayları al
    const url = '/projects/' + window.issueLifecycleData.projectId + '/issue_lifecycle/details';
    fetch(url + '?issue_id=' + issueId, {
      method: 'GET',
      headers: {
        'Accept': 'application/json',
        'X-Requested-With': 'XMLHttpRequest'
      }
    })
    .then(function(response) {
      return response.json();
    })
    .then(function(data) {
      // Detay grafiğini oluştur
      createIssueDetailsChart(data.status_times);
      
      // Detay tablosunu oluştur
      createIssueDetailsTable(data.status_times);
      
      // Başlığı güncelle
      document.getElementById('panel-title').textContent = 
        '#' + data.issue_id + ' - ' + data.subject;
      
      // İçeriği göster
      loadingIndicator.style.display = 'none';
      contentArea.style.display = 'block';
    })
    .catch(function(error) {
      console.error('Detaylar yüklenirken hata:', error);
      loadingIndicator.textContent = 'Hata: Detaylar yüklenemedi';
    });
  }

  // İş detay grafiğini oluştur
  function createIssueDetailsChart(statusTimes) {
    if (!checkChartJs()) {
      return;
    }
    
    const ctx = document.getElementById('issue-details-chart');
    if (!ctx) {
      return;
    }
    
    // Mevcut grafiği temizle
    const existingChart = Chart.getChart(ctx);
    if (existingChart) {
      existingChart.destroy();
    }
    
    const labels = statusTimes.map(function(st) {
      return st.status_name;
    });
    const values = statusTimes.map(function(st) {
      return st.time_spent_hours;
    });
    
    new Chart(ctx, {
      type: 'pie',
      data: {
        labels: labels,
        datasets: [{
          data: values,
          backgroundColor: generateColors(statusTimes.length),
          borderColor: '#fff',
          borderWidth: 2
        }]
      },
      options: {
        responsive: true,
        maintainAspectRatio: true,
        plugins: {
          legend: {
            position: 'right'
          },
          tooltip: {
            callbacks: {
              label: function(context) {
                const label = context.label || '';
                const value = context.parsed || 0;
                const total = context.dataset.data.reduce(function(a, b) { return a + b; }, 0);
                const percentage = total > 0 ? ((value / total) * 100).toFixed(1) : 0;
                return label + ': ' + value.toFixed(2) + ' saat (' + percentage + '%)';
              }
            }
          }
        }
      }
    });
  }

  // İş detay tablosunu oluştur
  function createIssueDetailsTable(statusTimes) {
    const container = document.getElementById('issue-details-table-container');
    if (!container) {
      return;
    }
    
    let html = '<table><thead><tr>';
    html += '<th>Durum</th>';
    html += '<th>Harcanan Zaman (Saat)</th>';
    html += '<th>Kullanıcı</th>';
    html += '<th>Değişiklik Tarihi</th>';
    html += '</tr></thead><tbody>';
    
    statusTimes.forEach(function(st) {
      html += '<tr>';
      html += '<td>' + escapeHtml(st.status_name) + '</td>';
      html += '<td>' + st.time_spent_hours.toFixed(2) + '</td>';
      html += '<td>' + escapeHtml(st.user_name) + '</td>';
      html += '<td>' + formatDate(st.changed_at) + '</td>';
      html += '</tr>';
    });
    
    html += '</tbody></table>';
    container.innerHTML = html;
  }

  // Detay panelini kapat
  function closeDetailsPanel() {
    const panel = document.getElementById('issue-details-panel');
    panel.classList.remove('open');
  }

  // Renk paleti oluştur
  function generateColors(count, alpha) {
    alpha = alpha || 1;
    const colors = [];
    const hueStep = 360 / count;
    
    for (let i = 0; i < count; i++) {
      const hue = i * hueStep;
      colors.push('hsla(' + hue + ', 70%, 60%, ' + alpha + ')');
    }
    
    return colors;
  }

  // HTML escape
  function escapeHtml(text) {
    const div = document.createElement('div');
    div.textContent = text;
    return div.innerHTML;
  }

  // Tarih formatla
  function formatDate(dateString) {
    const date = new Date(dateString);
    return date.toLocaleDateString('tr-TR') + ' ' + date.toLocaleTimeString('tr-TR');
  }

})();

