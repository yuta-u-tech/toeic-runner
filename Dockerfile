# TOEIC 教材生成の実行環境(公開)。入れるのは道具だけ:
#   TeX Live・日本語フォント・ffmpeg・Piper の公開音声・Python/Node の実行環境。
# Python の依存(公開パッケージのみ。requirements/ に写しを置く)は /opt/venv に焼き込む。
# コード・プロンプト・認証情報・codex は入れない(それらは実行時に private 側から取る)。
FROM ubuntu:24.04

ARG NODE_VERSION=22.12.0
ENV DEBIAN_FRONTEND=noninteractive PIPER_VOICES_DIR=/opt/piper-voices

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      ca-certificates curl git openssh-client openssl xz-utils \
      python3 python3-venv python3-pip \
      texlive-luatex texlive-latex-extra texlive-lang-japanese latexmk fonts-noto-cjk fonts-dejavu-core ffmpeg \
 && rm -rf /var/lib/apt/lists/*

# Node(codex を npm で入れるために使う。codex 本体はここに入れない)
RUN curl -fsSL "https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-x64.tar.xz" | tar -xJ -C /usr/local --strip-components=1

# Python 依存の焼き込み(実行時の pip install を no-op にして、毎回約2.5分の取得を省く)。
# private 側のワークフローは /opt/venv を .venv にリンクし、差分だけ pip install する。
COPY requirements/ /tmp/requirements/
RUN python3 -m venv /opt/venv \
 && /opt/venv/bin/pip install -q --no-cache-dir -r /tmp/requirements/requirements.txt -r /tmp/requirements/requirements-audio.txt \
 && rm -rf /tmp/requirements

# Piper の公開音声(rhasspy/piper-voices)
RUN mkdir -p "$PIPER_VOICES_DIR" \
 && for v in en_US-ryan-medium en_US-lessac-medium en_US-amy-medium; do \
      name="${v#en_US-}"; voice="${name%-medium}"; \
      base="https://huggingface.co/rhasspy/piper-voices/resolve/main/en/en_US/${voice}/medium/${v}"; \
      curl -fsSL -o "$PIPER_VOICES_DIR/${v}.onnx" "${base}.onnx"; \
      curl -fsSL -o "$PIPER_VOICES_DIR/${v}.onnx.json" "${base}.onnx.json"; \
    done

LABEL org.opencontainers.image.source="https://github.com/yuta-u-tech/toeic-runner"
