# toeic-runner

TOEIC 教材生成の GitHub Actions が使う実行環境イメージ(`ghcr.io/yuta-u-tech/toeic-runner`)。公開リポジトリ。

入れるもの: TeX Live・日本語フォント・ffmpeg・Piper の公開音声・Python と Node の実行環境。
**入れないもの**: コード・プロンプト・認証情報・Python 依存リスト・codex。これらは実行時に private の `toeic-engine` 側から取る。

## 更新

- Dockerfile を変えて main へ push → 自動でビルド
- 毎月1日にも自動で再ビルド
- 手動: Actions の build-image を実行(`node_version` で Node を上げられる)
- 音声を足す・変える: Dockerfile の `for v in …` を編集
- codex のバージョンや使うモデルは、イメージではなく `toeic-engine` のワークフロー(`CODEX_VERSION`)とコードで管理する
