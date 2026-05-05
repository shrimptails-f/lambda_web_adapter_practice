# 環境構築手順
## ソースをクローン
## .envをコピー
```bash
cp .devcontainer/.env.sample .devcontainer/.env
```
## AWSのクレデンシャルを設定
`.devcontainer/.env` に以下を設定してください。

```dotenv
AWS_ACCESS_KEY_ID=
AWS_SECRET_ACCESS_KEY=
AWS_DEFAULT_REGION=ap-northeast-1
```

## VsCodeでプロジェクトフォルダーを開く
## Reopen in Containerを押下
Ctrl Shift P → Reopen in containerと入力して実行

# デプロイ手順
## SAMでビルド
```bash
sam build
```

## 初回デプロイ
```bash
sam deploy --guided --resolve-image-repos
```

初回は対話形式で設定します。今回の想定値は以下です。

- Stack Name: `go-lwa-poc`
- AWS Region: `ap-northeast-1`
- Confirm changes before deploy: `y`
- Allow SAM CLI IAM role creation: `y`
- Disable rollback: `y`
- Function URL has no authentication. Is this okay?: `y`
- Save arguments to configuration file: `y`

## 2回目以降のデプロイ
```bash
sam deploy
```

## デプロイ結果の確認
デプロイが完了すると、CloudFormation Outputs に Function URL が表示されます。

valueに表示されるURLにアクセスして、`Hello, Lambda Web Adapter!`と表示されれば完了です。
```
Outputs               
-------------------------------------------------------------------------------------------------
Key                 FunctionUrl                                                                 
Description         Lambda Function URL                                                         
Value               https:/hogehoge.lambda-url.ap-northeast-1.on.aws/  
-------------------------------------------------------------------------------------------------
```

# 削除手順
## SAMで削除
```bash
sam delete
```

`samconfig.toml` がある場合は、その設定を使ってスタックを削除できます。
スタック名を明示する場合は以下です。

```bash
sam delete --stack-name go-lwa-poc
```

## AWS Consoleで削除
AWS SAMでデプロイしたリソースはCloudFormationスタックとして管理されます。
そのため、AWS Consoleでは以下を確認してください。

1. CloudFormation
2. Stacks
3. `go-lwa-poc` を選択
4. Delete

## 削除後の確認
- Lambda関数は `Lambda > Functions` で確認
- Function URLは対象Lambdaの設定画面で確認
- ECRのイメージやリポジトリが残っていないか `ECR > Repositories` で確認
