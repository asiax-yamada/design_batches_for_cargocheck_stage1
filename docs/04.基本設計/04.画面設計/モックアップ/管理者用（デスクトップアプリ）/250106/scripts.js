// サイドメニューの開閉
document.querySelector('.sidebar-toggle').addEventListener('click', function() {
    document.querySelector('.sidebar').classList.toggle('collapsed');
});
// 詳細検索の開閉
document.querySelector('.detail-toggle').addEventListener('click', function() {
    const detailPanel = document.querySelector('.search-detail');
    const isHidden = detailPanel.style.display === 'none';
    detailPanel.style.display = isHidden ? 'block' : 'none';
    this.textContent = isHidden ? '▲ 詳細条件' : '▼ 詳細条件';
});
// グリッドのソート機能
document.querySelectorAll('.grid th').forEach(header => {
    header.addEventListener('click', function() {
        const table = this.closest('table');
        const rows = Array.from(table.querySelectorAll('tbody tr'));
        const index = Array.from(this.parentElement.children).indexOf(this);
        
        rows.sort((a, b) => {
            const aValue = a.children[index].textContent;
            const bValue = b.children[index].textContent;
            return aValue.localeCompare(bValue);
        });
        if (this.classList.contains('sorted-asc')) {
            rows.reverse();
            this.classList.remove('sorted-asc');
            this.classList.add('sorted-desc');
        } else {
            this.classList.remove('sorted-desc');
            this.classList.add('sorted-asc');
        }
        table.querySelector('tbody').append(...rows);
    });
});
// MAWBグリッドの行選択と貨物表示の連動
document.querySelectorAll('.mawb-grid .grid tbody tr').forEach(row => {
    row.addEventListener('click', function() {
        // 選択状態の更新
        document.querySelectorAll('.mawb-grid .grid tbody tr').forEach(r => {
            r.classList.remove('selected');
        });
        this.classList.add('selected');
        // 選択されたMAWBの取得
        const selectedMawb = this.getAttribute('data-mawb');
        // 貨物一覧の更新
        document.querySelectorAll('.cargo-grid .cargo-row').forEach(cargoRow => {
            if (cargoRow.getAttribute('data-mawb') === selectedMawb) {
                cargoRow.classList.remove('hidden');
            } else {
                cargoRow.classList.add('hidden');
            }
        });
    });
});
// 初期表示時に最初のMAWBを選択状態にする
const firstMawbRow = document.querySelector('.mawb-grid .grid tbody tr');
if (firstMawbRow) {
    firstMawbRow.click();
}
// グリッドのソート機能（両方のグリッドに適用）
document.querySelectorAll('.grid th').forEach(header => {
    header.addEventListener('click', function() {
        const table = this.closest('table');
        const tbody = table.querySelector('tbody');
        const rows = Array.from(tbody.querySelectorAll('tr:not(.hidden)'));
        const index = Array.from(this.parentElement.children).indexOf(this);
        
        rows.sort((a, b) => {
            const aValue = a.children[index].textContent;
            const bValue = b.children[index].textContent;
            return aValue.localeCompare(bValue);
        });
        if (this.classList.contains('sorted-asc')) {
            rows.reverse();
            this.classList.remove('sorted-asc');
            this.classList.add('sorted-desc');
        } else {
            this.classList.remove('sorted-desc');
            this.classList.add('sorted-asc');
        }
        tbody.append(...rows);
    });
});


// scripts.js に追加

// タブ管理
document.addEventListener('DOMContentLoaded', function() {
    const tabList = document.querySelector('.tab-list');
    const addTabButton = document.querySelector('.add-tab');
    let tabCounter = 1;

    // タブクリックイベント
    tabList.addEventListener('click', function(e) {
        // タブ閉じるボタンのクリック
        if (e.target.classList.contains('tab-close')) {
            const tab = e.target.parentElement;
            const tabContent = document.getElementById(tab.dataset.tab);
            
            // タブが1つしかない場合は閉じない
            if (document.querySelectorAll('.tab').length <= 1) {
                return;
            }

            // アクティブタブを閉じる場合、隣のタブをアクティブにする
            if (tab.classList.contains('active')) {
                const nextTab = tab.nextElementSibling;
                const prevTab = tab.previousElementSibling;
                if (nextTab && !nextTab.classList.contains('add-tab')) {
                    activateTab(nextTab);
                } else if (prevTab) {
                    activateTab(prevTab);
                }
            }

            // タブとコンテンツを削除
            tab.remove();
            if (tabContent) {
                tabContent.remove();
            }
            return;
        }

        // タブ切り替え
        if (e.target.classList.contains('tab')) {
            activateTab(e.target);
        }
    });

    // 新規タブ追加
    addTabButton.addEventListener('click', function() {
        const newTabId = `tab-${tabCounter++}`;
        
        // 新しいタブを作成
        const tab = document.createElement('div');
        tab.className = 'tab';
        tab.dataset.tab = newTabId;
        tab.innerHTML = `
            NewTAB
            <span class="tab-close">×</span>
        `;

        // 新しいタブコンテンツを作成
        const content = document.createElement('div');
        content.className = 'tab-content';
        content.id = newTabId;
        
        // テンプレートコンテンツをクローン
        const template = document.getElementById('air-import');
        content.innerHTML = template.innerHTML;

        // タブとコンテンツを追加
        addTabButton.before(tab);
        document.querySelector('.tab-container').appendChild(content);

        // 新しいタブをアクティブにする
        activateTab(tab);
    });

    // タブをアクティブにする関数
    function activateTab(tab) {
        // 現在のアクティブタブを非アクティブにする
        document.querySelectorAll('.tab').forEach(t => t.classList.remove('active'));
        document.querySelectorAll('.tab-content').forEach(c => c.classList.remove('active'));

        // 選択されたタブをアクティブにする
        tab.classList.add('active');
        const content = document.getElementById(tab.dataset.tab);
        if (content) {
            content.classList.add('active');
        }
    }
});

// 検索フォームのバリデーション
document.querySelector('.search-main').addEventListener('submit', function(e) {
    e.preventDefault();
    
    const mawb = document.querySelector('input[name="mawb"]').value.trim();
    const hawb = document.querySelector('input[name="hawb"]').value.trim();
    const invoiceNo = document.querySelector('input[name="invoice-no"]').value.trim();
    const arrivalDateFrom = document.querySelector('input[name="arrival-date-from"]').value.trim();
    const arrivalDateTo = document.querySelector('input[name="arrival-date-to"]').value.trim();

    // エラーメッセージ要素の取得または作成
    let errorMsgElement = document.querySelector('.search-error-message');
    if (!errorMsgElement) {
        errorMsgElement = document.createElement('div');
        errorMsgElement.className = 'search-error-message text-red-600 text-sm mt-2';
        document.querySelector('.search-main').appendChild(errorMsgElement);
    }

    // バリデーションチェック
    if (!mawb && !hawb && !invoiceNo && !arrivalDateFrom && !arrivalDateTo) {
        errorMsgElement.textContent = '検索条件を1つ以上入力してください。';
        errorMsgElement.style.display = 'block';
        return;
    }

    // 日付範囲のバリデーション
    if ((arrivalDateFrom && !arrivalDateTo) || (!arrivalDateFrom && arrivalDateTo)) {
        errorMsgElement.textContent = '到着日の範囲を正しく入力してください。';
        errorMsgElement.style.display = 'block';
        return;
    }

    // バリデーション成功時
    errorMsgElement.style.display = 'none';
    // ここに検索処理を実装
});

// 入力フィールドの変更監視
document.querySelectorAll('.search-main input').forEach(input => {
    input.addEventListener('input', function() {
        const errorMsgElement = document.querySelector('.search-error-message');
        if (errorMsgElement) {
            errorMsgElement.style.display = 'none';
        }
    });
});

// クリアボタンのイベントハンドラ
document.querySelector('.clear-btn').addEventListener('click', function() {
    document.querySelectorAll('.search-main input').forEach(input => {
        input.value = '';
    });
    const errorMsgElement = document.querySelector('.search-error-message');
    if (errorMsgElement) {
        errorMsgElement.style.display = 'none';
    }
});

// グリッドのソート機能（両方のグリッドに適用）

// 検索フィールドの複数選択機能
document.addEventListener('DOMContentLoaded', function() {
    // 選択モーダル用のHTML要素を作成
    const modalTemplate = `
        <div class="search-select-modal" style="display: none;">
            <div class="modal-content">
                <div class="modal-header">
                    <h3 class="modal-title"></h3>
                    <button type="button" class="modal-close">×</button>
                </div>
                <div class="modal-body">
                    <div class="modal-search">
                        <input type="text" class="modal-search-input" placeholder="検索">
                    </div>
                    <div class="modal-grid">
                        <table class="grid">
                            <thead>
                                <tr>
                                    <th class="checkbox-cell">
                                        <input type="checkbox" class="select-all">
                                    </th>
                                    <th>番号</th>
                                    <th>ステータス</th>
                                </tr>
                            </thead>
                            <tbody class="selectable-items">
                            </tbody>
                        </table>
                    </div>
                    <div class="selected-items">
                        <div class="selected-header">
                            <h4>選択済み項目</h4>
                            <span class="selected-count">0 件</span>
                        </div>
                        <div class="selected-list"></div>
                    </div>
                    <div class="modal-footer">
                        <div class="modal-buttons">
                            <button type="button" class="clear-selection">クリア</button>
                            <button type="button" class="add-selection">追加</button>
                            <button type="button" class="apply-selection">確定</button>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    `;
    document.body.insertAdjacentHTML('beforeend', modalTemplate);

    // 入力フィールドの取得と選択ボタンの追加
    const mawbField = document.querySelector('input[name="mawb"]').parentElement;
    const hawbField = document.querySelector('input[name="hawb"]').parentElement;
    const invoiceField = document.querySelector('input[name="invoice-no"]').parentElement;
    
    const createSelectButton = (fieldName) => {
        const button = document.createElement('button');
        button.type = 'button';
        button.className = 'select-button';
        button.textContent = '選択';
        button.setAttribute('data-field', fieldName);
        return button;
    };

    mawbField.appendChild(createSelectButton('mawb'));
    hawbField.appendChild(createSelectButton('hawb'));
    invoiceField.appendChild(createSelectButton('invoice'));

    // 選択モーダルの制御
    const modal = document.querySelector('.search-select-modal');
    const selectedItems = {
        mawb: new Set(),
        hawb: new Set(),
        invoice: new Set()
    };
    let currentFieldType = '';
    let tempSelectedItems = new Set();

    // ダミーデータ
    const dummyData = {
        mawb: [
            { id: '988-12345678', status: '搬入済' },
            { id: '988-23456789', status: '通関中' },
            { id: '988-34567890', status: '搬出済' }
        ],
        hawb: [
            { id: '1234567890', status: '搬入済' },
            { id: '2345678901', status: '通関中' },
            { id: '3456789012', status: '搬出済' }
        ],
        invoice: [
            { id: 'INV-12345678', status: '搬入済' },
            { id: 'INV-23456789', status: '通関中' },
            { id: 'INV-34567890', status: '搬出済' }
        ]
    };

    // 選択ボタンクリックイベント
    document.querySelectorAll('.select-button').forEach(button => {
        button.addEventListener('click', function() {
            const fieldType = this.getAttribute('data-field');
            openModal(fieldType);
        });
    });

    function openModal(fieldType) {
        currentFieldType = fieldType;
        const modalTitle = modal.querySelector('.modal-title');
        
        switch(fieldType) {
            case 'mawb':
                modalTitle.textContent = 'MAWB選択';
                break;
            case 'hawb':
                modalTitle.textContent = 'HAWB選択';
                break;
            case 'invoice':
                modalTitle.textContent = '送り状番号選択';
                break;
        }
        
        tempSelectedItems = new Set(selectedItems[fieldType]);
        
        updateModalGrid(fieldType);
        updateSelectedItemsList();
        updateSelectedCount();
        
        modal.style.display = 'block';
    }

    function updateModalGrid(fieldType) {
        const tbody = modal.querySelector('.selectable-items');
        tbody.innerHTML = '';
        
        dummyData[fieldType].forEach(item => {
            const row = document.createElement('tr');
            row.innerHTML = `
                <td class="checkbox-cell">
                    <input type="checkbox" value="${item.id}">
                </td>
                <td>${item.id}</td>
                <td>${item.status}</td>
            `;
            tbody.appendChild(row);
        });

        tempSelectedItems.forEach(id => {
            const checkbox = tbody.querySelector(`input[value="${id}"]`);
            if (checkbox) checkbox.checked = true;
        });
    }

    function updateSelectedItemsList() {
        const selectedList = modal.querySelector('.selected-list');
        selectedList.innerHTML = '';
        
        tempSelectedItems.forEach(id => {
            const item = document.createElement('div');
            item.className = 'selected-item';
            item.innerHTML = `
                <span>${id}</span>
                <button type="button" class="remove-item" data-id="${id}">×</button>
            `;
            selectedList.appendChild(item);
        });
    }

    // 追加ボタンのイベントハンドラ
    modal.querySelector('.add-selection').addEventListener('click', () => {
        const newSelectedItems = Array.from(modal.querySelectorAll('.selectable-items input[type="checkbox"]:checked'))
            .map(checkbox => checkbox.value);
        
        newSelectedItems.forEach(item => tempSelectedItems.add(item));
        
        modal.querySelectorAll('.selectable-items input[type="checkbox"]').forEach(checkbox => {
            checkbox.checked = false;
        });
        modal.querySelector('.select-all').checked = false;
        
        updateSelectedItemsList();
        updateSelectedCount();
    });

    // 確定ボタンのイベントハンドラ
    modal.querySelector('.apply-selection').addEventListener('click', () => {
        selectedItems[currentFieldType] = new Set(tempSelectedItems);
        
        const input = document.querySelector(`input[name="${currentFieldType === 'invoice' ? 'invoice-no' : currentFieldType}"]`);
        input.value = Array.from(selectedItems[currentFieldType]).join(', ');
        
        modal.style.display = 'none';
    });

    // 選択解除ボタンのイベントハンドラ
    modal.querySelector('.selected-list').addEventListener('click', (e) => {
        if (e.target.classList.contains('remove-item')) {
            const id = e.target.getAttribute('data-id');
            tempSelectedItems.delete(id);
            updateSelectedItemsList();
            updateSelectedCount();
        }
    });

    // クリアボタンの処理
    modal.querySelector('.clear-selection').addEventListener('click', () => {
        tempSelectedItems.clear();
        modal.querySelectorAll('.selectable-items input[type="checkbox"]').forEach(checkbox => {
            checkbox.checked = false;
        });
        modal.querySelector('.select-all').checked = false;
        updateSelectedItemsList();
        updateSelectedCount();
    });

    // 全選択/解除の処理
    modal.querySelector('.select-all').addEventListener('change', function() {
        const checkboxes = modal.querySelectorAll('.selectable-items input[type="checkbox"]');
        checkboxes.forEach(checkbox => checkbox.checked = this.checked);
    });

    // モーダルを閉じる処理
    modal.querySelector('.modal-close').addEventListener('click', () => {
        modal.style.display = 'none';
    });

    // モーダル内検索機能
    modal.querySelector('.modal-search-input').addEventListener('input', function() {
        const searchText = this.value.toLowerCase();
        const rows = modal.querySelectorAll('.selectable-items tr');
        
        rows.forEach(row => {
            const text = row.textContent.toLowerCase();
            row.style.display = text.includes(searchText) ? '' : 'none';
        });
    });

    // 選択件数の表示を更新
    function updateSelectedCount() {
        const count = tempSelectedItems.size;
        modal.querySelector('.selected-count').textContent = `${count} 件`;
    }

    // モーダル外クリックで閉じる
    window.addEventListener('click', (e) => {
        if (e.target === modal) {
            modal.style.display = 'none';
        }
    });
});

// scripts.js に以下を追加

// MAWB一覧のチェックボックス機能
document.addEventListener('DOMContentLoaded', function() {
    const selectAllCheckbox = document.getElementById('select-all-mawb');
    const mawbCheckboxes = document.querySelectorAll('.mawb-checkbox');

    // 全選択/解除の処理
    selectAllCheckbox.addEventListener('change', function() {
        const isChecked = this.checked;
        mawbCheckboxes.forEach(checkbox => {
            checkbox.checked = isChecked;
            updateRowSelection(checkbox);
        });
    });

    // 個別チェックボックスの処理
    mawbCheckboxes.forEach(checkbox => {
        checkbox.addEventListener('change', function() {
            updateRowSelection(this);
            updateSelectAllCheckbox();
        });
    });

    // 行の選択状態を更新する関数
    function updateRowSelection(checkbox) {
        const row = checkbox.closest('tr');
        if (checkbox.checked) {
            row.classList.add('selected-row');
        } else {
            row.classList.remove('selected-row');
        }
    }

    // 全選択チェックボックスの状態を更新する関数
    function updateSelectAllCheckbox() {
        const totalCheckboxes = mawbCheckboxes.length;
        const checkedCheckboxes = Array.from(mawbCheckboxes).filter(cb => cb.checked).length;

        if (checkedCheckboxes === 0) {
            selectAllCheckbox.checked = false;
            selectAllCheckbox.indeterminate = false;
        } else if (checkedCheckboxes === totalCheckboxes) {
            selectAllCheckbox.checked = true;
            selectAllCheckbox.indeterminate = false;
        } else {
            selectAllCheckbox.checked = false;
            selectAllCheckbox.indeterminate = true;
        }
    }

    // チェックボックスクリック時の行選択の伝播を防ぐ
    document.querySelectorAll('.checkbox-cell').forEach(cell => {
        cell.addEventListener('click', function(e) {
            e.stopPropagation();
        });
    });

    // 選択された行のデータを取得する関数
    function getSelectedMawbData() {
        return Array.from(mawbCheckboxes)
            .filter(cb => cb.checked)
            .map(cb => cb.value);
    }
});

// HPK出力モーダルの制御
document.addEventListener('DOMContentLoaded', function() {
    const hpkModal = document.getElementById('hpkModal');
    const closeBtn = hpkModal.querySelector('.hpk-modal-close');
    const cancelBtn = hpkModal.querySelector('.hpk-modal-cancel');
    const submitBtn = hpkModal.querySelector('.hpk-modal-submit');

    // F3キーでHPK出力モーダルを表示
    document.addEventListener('keydown', function(e) {
        if (e.key === 'F3') {
            e.preventDefault();
            openHpkModal();
        }
    });

    // HPK出力ボタンのクリックイベント
    document.querySelectorAll('.function-buttons').forEach(buttons => {
        const hpkButton = Array.from(buttons.children).find(btn => 
            btn.textContent.includes('HPK出力'));
        if (hpkButton) {
            hpkButton.addEventListener('click', openHpkModal);
        }
    });

    // モーダルを開く処理
    function openHpkModal() {
        // 選択された行のデータを取得（例として固定値を設定）
        const selectedData = {
            arrivalDate: '2024-10-01',
            flightNo: 'JL106',
            arrivalAirport: 'HND'
        };

        // フォームに値を設定
        document.getElementById('arrivalDate').value = selectedData.arrivalDate;
        document.getElementById('flightNo').value = selectedData.flightNo;
        document.getElementById('arrivalAirport').value = selectedData.arrivalAirport;

        // モーダルを表示
        hpkModal.style.display = 'flex';
    }

    // モーダルを閉じる処理
    function closeHpkModal() {
        hpkModal.style.display = 'none';
    }

    // 閉じるボタンのイベント
    closeBtn.addEventListener('click', closeHpkModal);
    cancelBtn.addEventListener('click', closeHpkModal);

    // 出力ボタンのイベント
    submitBtn.addEventListener('click', function() {
        // ここにHPK出力の処理を実装
        console.log('HPK出力処理を実行');
        closeHpkModal();
    });

    // モーダル外クリックで閉じる
    hpkModal.addEventListener('click', function(e) {
        if (e.target === hpkModal) {
            closeHpkModal();
        }
    });
});

// タブ切り替え
document.querySelectorAll('.tab-button').forEach(button => {
    button.addEventListener('click', function() {
        // タブの切り替え
        document.querySelectorAll('.tab-button').forEach(btn => {
            btn.classList.remove('active');
        });
        this.classList.add('active');

        // フォームの切り替え
        document.querySelectorAll('.import-form').forEach(form => {
            form.classList.remove('form-active');
        });
        document.querySelector('.' + this.dataset.target).classList.add('form-active');
    });
});

// ファイルドロップ処理
const dropArea = document.querySelector('.file-drop-area');
const fileInput = document.getElementById('fileInput');

['dragenter', 'dragover', 'dragleave', 'drop'].forEach(eventName => {
    dropArea.addEventListener(eventName, preventDefaults, false);
});

function preventDefaults(e) {
    e.preventDefault();
    e.stopPropagation();
}

['dragenter', 'dragover'].forEach(eventName => {
    dropArea.addEventListener(eventName, highlight, false);
});

['dragleave', 'drop'].forEach(eventName => {
    dropArea.addEventListener(eventName, unhighlight, false);
});

function highlight(e) {
    dropArea.classList.add('drag-over');
}

function unhighlight(e) {
    dropArea.classList.remove('drag-over');
}

dropArea.addEventListener('drop', handleDrop, false);
fileInput.addEventListener('change', handleFileSelect, false);

function handleDrop(e) {
    const dt = e.dataTransfer;
    const files = dt.files;
    handleFiles(files);
}

function handleFileSelect(e) {
    const files = e.target.files;
    handleFiles(files);
}

function handleFiles(files) {
    if (files.length > 0) {
        const file = files[0];
        // ファイル形式チェック
        if (!file.name.endsWith('.csv') && !file.name.endsWith('.xlsx')) {
            alert('CSVまたはExcelファイルを選択してください。');
            return;
        }
        
        // ファイルサイズチェック（例：10MB以下）
        if (file.size > 10 * 1024 * 1024) {
            alert('ファイルサイズは10MB以下にしてください。');
            return;
        }

        // TODO: ファイル読み込み処理の実装
        console.log('Processing file:', file.name);
    }
}

// 確定ボタンの制御
const confirmButton = document.getElementById('confirmButton');
confirmButton.addEventListener('click', function() {
    // エラーチェック
    const hasErrors = document.querySelectorAll('.preview-table tr.error').length > 0;
    
    if (hasErrors) {
        alert('エラーが存在する場合は確定できません。');
        return;
    }

    // 確認ダイアログ
    if (confirm('マニフェストの取込を確定しますか？')) {
        // TODO: 確定処理の実装
        console.log('Manifest import confirmed');
    }
});
