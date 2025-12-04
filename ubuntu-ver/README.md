# Ubuntu GPU 版说明（ubuntu-ver）

为带 NVIDIA GPU + CUDA 的 Ubuntu 环境准备的轻量入口，复用项目现有的 Python 脚本与模型下载器，方便拉起日文转中文的转录翻译。

## 特点
- 直接调用项目 `infer.py`，保持与 Windows BAT 相同的默认参数（音频/视频后缀、字幕格式、CUDA 设备）。
- 提供脚本化入口：`run_gpu.sh` 一键运行，`download-models.sh` 拉取必需模型。
- 兼容 conda 或纯 venv，按 CUDA 版本选择合适的 onnxruntime-gpu。
- 低显存/批量模式通过环境变量开关，不改代码。

## 目录
- `run_gpu.sh`：GPU 运行入口，支持环境变量定制。
- `download-models.sh`：模型下载包装脚本。
- `requirements.txt`：基础 Python 依赖（CUDA 库由驱动/conda 提供）。

## 准备环境
前置：Ubuntu 20.04/22.04，`nvidia-smi` 可用，`sudo apt-get install ffmpeg`，Python 3.10，联网可下模型。

### 方案 A：conda / mamba（推荐，自动带 CUDA runtime）
```bash
# 依据驱动选择 CUDA 版：11.8 / 12.2 / 12.8
mamba env create -f environment-cuda122.yml   # 没装 mamba 时用 conda env create
conda activate faster-whisper-cu122

# 安装匹配 CUDA 的 ONNX Runtime GPU：
#   CUDA 11.8 -> onnxruntime-gpu==1.17.1
#   CUDA 12.2/12.8 -> onnxruntime-gpu==1.18.0
mamba install -n faster-whisper-cu122 'onnxruntime-gpu==1.18.0'  # CUDA 11.8 请改 1.17.1；没装 mamba 用 pip
```

### 方案 B：Python venv
```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r ubuntu-ver/requirements.txt
pip install 'onnxruntime-gpu==1.18.0'  # CUDA 11.8 改 1.17.1
```

## 下载模型
（在仓库根目录执行）
```bash
# 拉取必需的 VAD；如需主模型可加 --hf-model
./ubuntu-ver/download-models.sh --hf-model 'chickenrice0721/whisper-large-v2-translate-zh-v0.2-st-ct2'
```
模型保存到 `models/`。

## 运行用法
```bash
# 基本 GPU 运行（自动 compute_type）
./ubuntu-ver/run_gpu.sh /path/to/media_or_folder

# 低显存：强制 int8 推理 + 自定义输出目录
COMPUTE_TYPE=int8_float16 OUTPUT_DIR=output ./ubuntu-ver/run_gpu.sh /path/to/file_or_dir

# 批处理加速（需更大显存）
ENABLE_BATCHING=1 MAX_BATCH_SIZE=8 ./ubuntu-ver/run_gpu.sh /path/to/media
```

默认与 Windows BAT 对齐：
- 后缀：`mp3,wav,flac,m4a,aac,ogg,wma,mp4,mkv,avi,mov,webm,flv,wmv`
- 字幕：`srt,vtt,lrc`
- 设备：`cuda`，compute_type 自动优先 float16/bfloat16

脚本会把额外参数透传给 `infer.py`，可追加 `--overwrite`、`--log_level=INFO` 等。

## 快速自检
```bash
python - <<'PY'
import onnxruntime as ort
print(ort.get_available_providers())
PY
```
若无 `CUDAExecutionProvider`，请确认驱动版本与所装 `onnxruntime-gpu`、conda CUDA 版本匹配。***
