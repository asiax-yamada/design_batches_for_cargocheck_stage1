# API 基本設計ガイドライン

## 1. API設計の基本原則

### 1.1 RESTful原則
- リソース指向設計: APIはリソースを中心に設計
- ステートレス通信: 各リクエストは独立して完結
- キャッシュ可能性: 適切なキャッシュ制御の実装
- 統一インターフェース: 標準的なHTTPメソッドとステータスコードの使用
- レイヤード構造: 関心の分離と階層化

### 1.2 設計方針
- シンプルさ: 単純で直感的なインターフェース
- 一貫性: 命名規則やレスポンス形式の統一
- 柔軟性: 将来の拡張を考慮した設計
- 後方互換性: バージョニングによる互換性維持
- セキュリティ: 包括的なセキュリティ対策の実装

## 2. URIデザイン

### 2.1 基本構造
```plaintext
/api/v1/{リソース名}/{リソースID}/{サブリソース名}
```

### 2.2 命名規則
- 複数形の名詞使用: /users, /products, /orders
- ケバブケース採用: /shipping-addresses, /order-items
- 小文字使用: /api/v1/users (○) vs /API/V1/Users
- 動詞は使用しない: /users (○) vs /getUser (×)
- 末尾のスラッシュなし: /api/v1/users (○) vs /api/v1/users/ (×)
- クエリパラメータはフィルタリング、ソート、ページネーション用

### 2.3 リソース階層の例
```plaintext
# 基本的なCRUD操作
GET    /api/v1/users             # ユーザー一覧取得
POST   /api/v1/users             # ユーザー作成
GET    /api/v1/users/{id}        # ユーザー詳細取得
PUT    /api/v1/users/{id}        # ユーザー更新
PATCH  /api/v1/users/{id}        # ユーザー部分更新
DELETE /api/v1/users/{id}        # ユーザー削除

# サブリソース
GET    /api/v1/users/{id}/orders # 特定ユーザーの注文一覧
POST   /api/v1/users/{id}/orders # 特定ユーザーの注文作成

# 一括操作
POST   /api/v1/users/batch       # 複数ユーザーの一括処理
```

## 3. リクエスト・レスポンス設計

### 3.1 HTTPメソッド
| メソッド | 用途 | 特徴 | 
|---------|------|------|
| GET | リソース取得 | 冪等性あり、キャッシュ可能 |
| POST | リソース作成 | 冪等性なし |
| PUT | リソース完全更新 | 冪等性あり |
| PATCH | リソース部分更新 | 冪等性なし |
| DELETE | リソース削除 | 冪等性あり |

### 3.2 ステータスコード
```plaintext
# 成功レスポンス
200 OK                    - リクエスト成功
201 Created              - リソース作成成功
202 Accepted             - 非同期処理受付
204 No Content           - 成功（返却データなし）

# クライアントエラー
400 Bad Request          - リクエスト不正
401 Unauthorized         - 認証エラー
403 Forbidden           - 認可エラー
404 Not Found           - リソース未発見
409 Conflict           - リソース競合
422 Unprocessable      - バリデーションエラー
429 Too Many Requests  - レート制限超過

# サーバーエラー
500 Internal Server Error - サーバーエラー
502 Bad Gateway          - ゲートウェイエラー
503 Service Unavailable  - サービス利用不可
```

### 3.3 標準レスポンス形式
```json
{
    "data": {
        // メインデータ
    },
    "meta": {
        "timestamp": "2024-01-20T10:00:00Z",
        "version": "1.0"
    },
    "pagination": {
        "currentPage": 1,
        "totalPages": 10,
        "pageSize": 20,
        "totalCount": 195
    },
    "errors": [
        {
            "code": "VALIDATION_ERROR",
            "message": "入力値が不正です",
            "details": "重量は0より大きい値を指定してください",
            "field": "weight"
        }
    ]
}
```

## 4. セキュリティ設計

### 4.1 認証・認可
```http
# 認証ヘッダー
Authorization: Bearer {jwt-token}

# JWTペイロード構造
{
    "sub": "user123",
    "iss": "https://api.example.com",
    "aud": "client-id",
    "exp": 1643673600,
    "iat": 1643670000,
    "scope": "read:users write:users",
    "roles": ["admin", "user"],
    "permissions": ["users.read", "users.write"]
}
```

### 4.2 セキュリティヘッダー
```http
# 必須セキュリティヘッダー
Strict-Transport-Security: max-age=31536000; includeSubDomains
X-Content-Type-Options: nosniff
X-Frame-Options: DENY
X-XSS-Protection: 1; mode=block
Content-Security-Policy: default-src 'self'

# APIキー（必要な場合）
X-API-Key: your-api-key
```

### 4.3 レート制限
```http
# レート制限ヘッダー
X-RateLimit-Limit: 100
X-RateLimit-Remaining: 95
X-RateLimit-Reset: 1640995200
X-RateLimit-Policy: 100;w=60
Retry-After: 120
```

### 4.4 CORS設定
```http
Access-Control-Allow-Origin: https://example.com
Access-Control-Allow-Methods: GET, POST, PUT, PATCH, DELETE, OPTIONS
Access-Control-Allow-Headers: Content-Type, Authorization, X-API-Key
Access-Control-Max-Age: 86400
Access-Control-Expose-Headers: X-RateLimit-Limit, X-RateLimit-Remaining
```

## 5. クエリパラメータ設計

### 5.1 ページネーション
```plaintext
# オフセットベース
GET /api/v1/users?page=2&pageSize=20
```

### 5.2 フィルタリング
```plaintext
# 基本フィルタ
GET /api/v1/products?status=active&category=electronics

# 高度なフィルタ
GET /api/v1/products?filter[price][gt]=1000&filter[price][lt]=5000
GET /api/v1/users?query=(status:active AND age>20) OR role:admin
```

### 5.3 ソート
```plaintext
GET /api/v1/users?sort=createdAt:desc,name:asc
```

### 5.4 フィールド選択
```plaintext
GET /api/v1/users?fields=id,name,email
GET /api/v1/orders?fields=id,total&expand=customer(id,name)
```

## 6. エラーハンドリング

### 6.1 バリデーションエラー
```json
{
    "errors": [
        {
            "code": "VALIDATION_ERROR",
            "message": "入力値が不正です",
            "details": "重量は0より大きい値を指定してください",
            "field": "weight"
        }
    ],
    "traceId": "abc-xyz-123",
    "timestamp": "2024-01-20T10:00:00Z"
}
```

### 6.2 ビジネスロジックエラー
```json
{
    "errors": [
        {
            "code": "BUSINESS_RULE_VIOLATION",
            "message": "指定された操作は実行できません",
            "details": "在庫が不足しています",
            "currentStock": 5,
            "requestedQuantity": 10,
            "suggestion": "数量を5個以下に調整してください"
        }
    ],
    "traceId": "def-uvw-456",
    "timestamp": "2024-01-20T10:00:00Z"
}
```

## 7. 監視・ロギング

### 7.1 ログ形式
```json
{
    "timestamp": "2024-01-20T10:00:00.000Z",
    "level": "INFO",
    "traceId": "abc123",
    "userId": "user123",
    "action": "USER_LOGIN",
    "resource": "/api/v1/login",
    "method": "POST",
    "statusCode": 200,
    "responseTime": 45,
    "clientIp": "192.168.1.1",
    "userAgent": "Mozilla/5.0...",
    "message": "User logged in successfully"
}
```

## 8. バージョン管理

### 8.1 バージョニング戦略
```plaintext
# URIバージョニング
/api/v1/users
/api/v2/users

# ヘッダーバージョニング
Accept: application/vnd.company.api+json;version=1.0
```

## 9. パフォーマンス最適化

### 9.1 圧縮
```http
# リクエストヘッダー
Accept-Encoding: gzip, deflate

# レスポンスヘッダー
Content-Encoding: gzip
```

# 以下、例としてMAWBに対するAPIのサンプルを記載します

## 1. MAWB一覧取得 (List Masters)

### Request
```http
GET /api/v1/masters?page=1&pageSize=20&sort=createdAt:desc&status=active
Authorization: Bearer {token}
```

### Success Response
```http
HTTP/1.1 200 OK
Content-Type: application/json

{
    "data": [
        {
            "masterId": "M001",
            "number": "M2024001",
            "transportMode": "AIR",
            "flightVesselNumber": "JL123",
            "departureDate": "2024-01-20",
            "origin": "HKG",
            "destination": "NRT",
            "status": "active",
            "createdAt": "2024-01-20T10:00:00Z",
            "updatedAt": "2024-01-20T10:00:00Z"
        },
        {
            "masterId": "M002",
            "number": "M2024002",
            "transportMode": "AIR",
            "flightVesselNumber": "NH456",
            "departureDate": "2024-01-21",
            "origin": "PVG",
            "destination": "NRT",
            "status": "active",
            "createdAt": "2024-01-20T11:00:00Z",
            "updatedAt": "2024-01-20T11:00:00Z"
        }
    ],
    "meta": {
        "timestamp": "2024-01-20T12:00:00Z",
        "version": "1.0"
    },
    "pagination": {
        "currentPage": 1,
        "totalPages": 5,
        "pageSize": 20,
        "totalCount": 100
    }
}
```

## 2. MAWB作成 (Create Master)

### Request
```http
POST /api/v1/masters
Authorization: Bearer {token}
Content-Type: application/json

{
    "number": "M2024003",
    "transportMode": "AIR",
    "flightVesselNumber": "CX789",
    "departureDate": "2024-01-22",
    "origin": "ICN",
    "destination": "NRT",
    "houses": [
        {
            "number": "H2024001",
            "cargoQuantity": 10,
            "preliminaryDeclarationType": 1
        }
    ]
}
```

### Success Response
```http
HTTP/1.1 201 Created
Content-Type: application/json
Location: /api/v1/masters/M003

{
    "data": {
        "masterId": "M003",
        "number": "M2024003",
        "transportMode": "AIR",
        "flightVesselNumber": "CX789",
        "departureDate": "2024-01-22",
        "origin": "ICN",
        "destination": "NRT",
        "status": "active",
        "houses": [
            {
                "houseId": "H001",
                "number": "H2024001",
                "cargoQuantity": 10,
                "preliminaryDeclarationType": 1,
                "status": "pending"
            }
        ],
        "createdAt": "2024-01-20T13:00:00Z",
        "updatedAt": "2024-01-20T13:00:00Z"
    },
    "meta": {
        "timestamp": "2024-01-20T13:00:00Z",
        "version": "1.0"
    }
}
```

## 3. MAWB詳細取得 (Get Master)

### Request
```http
GET /api/v1/masters/M001
Authorization: Bearer {token}
```

### Success Response
```http
HTTP/1.1 200 OK
Content-Type: application/json

{
    "data": {
        "masterId": "M001",
        "number": "M2024001",
        "transportMode": "AIR",
        "flightVesselNumber": "JL123",
        "departureDate": "2024-01-20",
        "origin": "HKG",
        "destination": "NRT",
        "status": "active",
        "houses": [
            {
                "houseId": "H001",
                "number": "H2024001",
                "cargoQuantity": 10,
                "preliminaryDeclarationType": 1,
                "status": "inbound",
                "cargos": [
                    {
                        "cargoId": "C001",
                        "barcodeNumber": "BC001",
                        "description": "Electronics",
                        "weight": 100.5,
                        "status": "inbound"
                    }
                ]
            }
        ],
        "createdAt": "2024-01-20T10:00:00Z",
        "updatedAt": "2024-01-20T10:00:00Z"
    },
    "meta": {
        "timestamp": "2024-01-20T14:00:00Z",
        "version": "1.0"
    }
}
```

## 4. MAWB更新 (Update Master)

### Request
```http
PUT /api/v1/masters/M001
Authorization: Bearer {token}
Content-Type: application/json

{
    "number": "M2024001",
    "transportMode": "AIR",
    "flightVesselNumber": "JL124",
    "departureDate": "2024-01-21",
    "origin": "HKG",
    "destination": "HND",
    "version": 1
}
```

### Success Response
```http
HTTP/1.1 200 OK
Content-Type: application/json

{
    "data": {
        "masterId": "M001",
        "number": "M2024001",
        "transportMode": "AIR",
        "flightVesselNumber": "JL124",
        "departureDate": "2024-01-21",
        "origin": "HKG",
        "destination": "HND",
        "status": "active",
        "version": 2,
        "createdAt": "2024-01-20T10:00:00Z",
        "updatedAt": "2024-01-20T15:00:00Z"
    },
    "meta": {
        "timestamp": "2024-01-20T15:00:00Z",
        "version": "1.0"
    }
}
```

## 5. MAWB部分更新 (Partial Update Master)

### Request
```http
PATCH /api/v1/masters/M001
Authorization: Bearer {token}
Content-Type: application/json

{
    "flightVesselNumber": "JL125",
    "destination": "HND",
    "version": 2
}
```

### Success Response
```http
HTTP/1.1 200 OK
Content-Type: application/json

{
    "data": {
        "masterId": "M001",
        "number": "M2024001",
        "transportMode": "AIR",
        "flightVesselNumber": "JL125",
        "departureDate": "2024-01-21",
        "origin": "HKG",
        "destination": "HND",
        "status": "active",
        "version": 3,
        "createdAt": "2024-01-20T10:00:00Z",
        "updatedAt": "2024-01-20T16:00:00Z"
    },
    "meta": {
        "timestamp": "2024-01-20T16:00:00Z",
        "version": "1.0"
    }
}
```

## 6. MAWB削除 (Delete Master)

### Request
```http
DELETE /api/v1/masters/M001
Authorization: Bearer {token}
```

### Success Response
```http
HTTP/1.1 200 OK
Content-Type: application/json

{
    "data": {
        "masterId": "M001",
        "status": "deleted",
        "deletedAt": "2024-01-20T17:00:00Z"
    },
    "meta": {
        "timestamp": "2024-01-20T17:00:00Z",
        "version": "1.0"
    }
}
```

## エラーレスポンス例

### バリデーションエラー
```http
HTTP/1.1 422 Unprocessable Entity
Content-Type: application/json

{
    "errors": [
        {
            "code": "VALIDATION_ERROR",
            "message": "入力値が不正です",
            "details": "便名は必須項目です",
            "field": "flightVesselNumber"
        }
    ],
    "meta": {
        "timestamp": "2024-01-20T18:00:00Z",
        "version": "1.0"
    }
}
```

### 競合エラー
```http
HTTP/1.1 409 Conflict
Content-Type: application/json

{
    "errors": [
        {
            "code": "CONCURRENCY_ERROR",
            "message": "データが他のユーザーによって更新されています",
            "details": "最新バージョンを取得して再度実行してください"
        }
    ],
    "meta": {
        "timestamp": "2024-01-20T18:00:00Z",
        "version": "1.0"
    }
}
```

### 認証エラー
```http
HTTP/1.1 401 Unauthorized
Content-Type: application/json

{
    "errors": [
        {
            "code": "AUTHENTICATION_ERROR",
            "message": "認証に失敗しました",
            "details": "有効なトークンを指定してください"
        }
    ],
    "meta": {
        "timestamp": "2024-01-20T18:00:00Z",
        "version": "1.0"
    }
}
```

### リソース未発見
```http
HTTP/1.1 404 Not Found
Content-Type: application/json

{
    "errors": [
        {
            "code": "RESOURCE_NOT_FOUND",
            "message": "指定されたMAWBが見つかりません",
            "details": "MasterId: M001"
        }
    ],
    "meta": {
        "timestamp": "2024-01-20T18:00:00Z",
        "version": "1.0"
    }
}
```