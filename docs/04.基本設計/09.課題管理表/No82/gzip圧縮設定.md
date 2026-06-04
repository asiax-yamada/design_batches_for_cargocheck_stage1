## gzip圧縮を有効にする (Nginxの場合)
- nginx.conf に設定を追加 `sudo vim /etc/nginx/conf.d/gzip.conf`

    ```
    gzip on;
    gzip_types application/json;
    gzip_min_length 256;
    gzip_comp_level 5;
    gzip_vary on;
    gzip_proxied any;
    ```

- 設定確認 `sudo nginx -t`

- 反映 `sudo systemctl reload nginx`

# DB テーブル追加
- idempotency_keys テーブルを作成

    `php artisan migrate --path=database/migrations/2025_08_11_000000_create_idempotency_keys.php`
    