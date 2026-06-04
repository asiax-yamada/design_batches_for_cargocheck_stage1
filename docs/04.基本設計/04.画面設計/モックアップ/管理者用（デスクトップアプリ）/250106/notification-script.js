// 通知パネルの制御
class NotificationPanel {
    constructor() {
        // 通知パネルの状態
        this.isOpen = false;
        
        // DOM要素の取得
        this.panel = document.getElementById('notificationPanel');
        // 🔔アイコンを持つメニュー項目を見つける
        this.notificationButton = Array.from(document.querySelectorAll('.menu-item')).find(item => 
            item.querySelector('i').textContent === '🔔'
        );
        this.closeButton = document.querySelector('.close-notification');
        
        if (this.panel && this.notificationButton && this.closeButton) {
            this.setupEventListeners();
        }
    }
    
    setupEventListeners() {
        // 通知ボタンのクリックイベント
        this.notificationButton.addEventListener('click', (e) => {
            e.preventDefault();
            e.stopPropagation();
            this.togglePanel();
        });
        
        // 閉じるボタンのクリックイベント
        this.closeButton.addEventListener('click', (e) => {
            e.preventDefault();
            this.closePanel();
        });
        
        // パネル外クリックで閉じる
        document.addEventListener('click', (e) => {
            if (this.isOpen && 
                !this.panel.contains(e.target) && 
                !this.notificationButton.contains(e.target)) {
                this.closePanel();
            }
        });
        
        // ESCキーで閉じる
        document.addEventListener('keydown', (e) => {
            if (e.key === 'Escape' && this.isOpen) {
                this.closePanel();
            }
        });
    }
    
    togglePanel() {
        if (this.isOpen) {
            this.closePanel();
        } else {
            this.openPanel();
        }
    }
    
    openPanel() {
        this.panel.classList.add('open');
        this.isOpen = true;
    }
    
    closePanel() {
        this.panel.classList.remove('open');
        this.isOpen = false;
    }
}

// DOMの読み込みが完了したら通知パネルを初期化
document.addEventListener('DOMContentLoaded', () => {
    const notificationPanel = new NotificationPanel();
});
