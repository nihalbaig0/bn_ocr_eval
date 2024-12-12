#!/bin/bash

# Check if required arguments are provided
if [ $# -ne 3 ]; then
    echo "Usage: $0 <image_directory> <character_dictionary_path> <groundtruth_file>"
    echo "Example: $0 ./test_image_dir ./bn_bornomala.txt ./groundtruth.txt"
    exit 1
fi

# Store command line arguments
IMAGE_DIR=$1
CHAR_DICT_PATH=$2
GROUNDTRUTH_FILE=$3

# Check if groundtruth file exists
if [ ! -f "$GROUNDTRUTH_FILE" ]; then
    echo "Error: Groundtruth file $GROUNDTRUTH_FILE does not exist!"
    echo "The groundtruth file should be in the format:"
    echo "image1.jpg    [{\"transcription\": \"text1\", \"points\": [[x1,y1],[x2,y2],[x3,y3],[x4,y4]]}]"
    echo "image2.jpg    [{\"transcription\": \"text2\", \"points\": [[x1,y1],[x2,y2],[x3,y3],[x4,y4]]}]"
    exit 1
fi

# Create working directory
mkdir -p paddleocr_workspace
cd paddleocr_workspace

# Install required packages
pip install paddleocr
pip install paddlepaddle-gpu
pip install gdown
python -m pip install paddlepaddle-gpu -i https://mirror.baidu.com/pypi/simple

# Clone the repository
git clone https://github.com/nihalbaig0/PaddleOCR-BN.git
cd PaddleOCR-BN
pip3 install -r requirements.txt

# Create directory for model files and results
mkdir -p BN-PP-OCRv3_rec_infer
mkdir -p inference_results

# Copy groundtruth file to the evaluation directory
cp "$GROUNDTRUTH_FILE" ./groundtruth.txt

# Download model files from Google Drive
gdown 1tNairLb8xSdegWd2I1fKGO5NLXLkj5uz
gdown 1d63PHIuldZQEUem0SEwMWAfRGu1Uopbi
gdown 1e5PE6LYVWwNEYdlx5L55rQYKohvM2Bso

# Move inference files
mv inference.* BN-PP-OCRv3_rec_infer/

# Download and extract English detection model
wget https://paddleocr.bj.bcebos.com/PP-OCRv3/english/en_PP-OCRv3_det_infer.tar
tar xf en_PP-OCRv3_det_infer.tar

# Download and extract Chinese server model
wget https://paddleocr.bj.bcebos.com/dygraph_v2.0/ch/ch_ppocr_server_v2.0_det_infer.tar
tar xf ch_ppocr_server_v2.0_det_infer.tar

# Download and extract Chinese PP-OCRv3 model
wget https://paddleocr.bj.bcebos.com/PP-OCRv3/chinese/ch_PP-OCRv3_det_infer.tar
tar xf ch_PP-OCRv3_det_infer.tar

# Run prediction with results saving
echo "Running inference..."
python3 tools/infer/predict_system.py \
    --image_dir="$IMAGE_DIR" \
    --det_model_dir="./en_PP-OCRv3_det_infer" \
    --rec_model_dir="./BN-PP-OCRv3_rec_infer" \
    --use_angle_cls=false \
    --rec_char_dict_path="$CHAR_DICT_PATH" \
    --use_space_char=True \
    --draw_img_save_dir="./inference_results" \
    --benchmark=False \
    --use_gpu=True \
    --det_limit_type=max

# Create directories for evaluation
mkdir -p save_gt_label
mkdir -p save_inference_label

# Convert ground truth and prediction labels to required format
echo "Converting labels to evaluation format..."
python3 tools/end2end/convert_ppocr_label.py \
    --mode=gt \
    --label_path="./groundtruth.txt" \
    --save_folder=save_gt_label

python3 tools/end2end/convert_ppocr_label.py \
    --mode=pred \
    --label_path="./inference_results/system_results.txt" \
    --save_folder=save_inference_label

# Run end-to-end evaluation
echo "Running end-to-end evaluation..."
python3 tools/end2end/eval_end2end.py ./save_gt_label/ ./save_inference_label/ bangla

# Print completion message
echo "Processing and evaluation complete!"
echo "- Results are saved in: ./inference_results/"
echo "- System results are saved in: ./inference_results/system_results.txt"
echo "- Visualization results are in the inference_results directory"