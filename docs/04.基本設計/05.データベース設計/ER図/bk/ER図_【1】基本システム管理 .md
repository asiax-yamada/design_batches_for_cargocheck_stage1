# 【1】基本システム管理

システム全体で使用される基本的なエンティティ

``` mermaid
erDiagram
    m_companies ||--o{ m_warehouses : "owns"
    m_companies ||--o{ m_users : "employs"
    m_companies ||--o{ m_customs_brokers : "contracts"
    m_users ||--o{ t_user_warehouse_access : "has"
    m_warehouses ||--o{ t_user_warehouse_access : "allows"

    m_companies {
        int company_id PK "企業ID"
        varchar code "企業識別コード"
        varchar name "企業名"
    }
    m_users {
        int user_id PK "ユーザーID"
        int company_id FK "企業ID"
        varchar username "ユーザー名"
        varchar password_hash "パスワードハッシュ"
        varchar role "権限"
        int current_warehouse_id FK "ユーザーの現在の倉庫"
    }
    t_user_warehouse_access {
        int user_id FK "ユーザーID"
        int warehouse_id FK "倉庫ID"
        varchar access_level "アクセスレベル"
    }
    m_warehouses {
        int warehouse_id PK "倉庫ID"
        int company_id FK "企業ID"
        varchar name "倉庫名"
        varchar code "蔵置場コード"
    }
    m_customs_brokers {
        int customs_broker_id PK "通関業者ID"
        int company_id FK "企業ID"
        varchar code "通関業者コード"
        varchar name "通関業者名"
    }
```

## 他のエンティティグループとの主な関連
- すべてのエンティティグループは `m_companies` テーブルを参照
- ユーザー操作に関連するすべての操作は `m_users` テーブルを参照
- 在庫管理および貨物管理は `m_warehouses` テーブルを参照
