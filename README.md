# Local LLM with Custom Prompt

This setup uses Docker to run a local LLM based on Llama 3.2 1B with a custom system prompt.

## Prerequisites

- Docker installed on your system.

## Setup

1. Build and run the container:
   ```bash
   docker-compose up --build
   ```

   Note: The first run may take several minutes as it downloads the base model and creates the custom model.

2. The LLM will be available at `http://localhost:11434`.

## GPU Support

Ollama makes it easy to get up and running with large language models locally.

### CPU only
If running without GPU, the above setup works.

### Nvidia GPU
Install the NVIDIA Container Toolkit.

#### Install with Apt
Configure the repository
```bash
curl -fsSL https://nvidia.github.io/libnvidia-container/gpgkey \
    | sudo gpg --dearmor -o /usr/share/keyrings/nvidia-container-toolkit-keyring.gpg
curl -s -L https://nvidia.github.io/libnvidia-container/stable/deb/nvidia-container-toolkit.list \
    | sed 's#deb https://#deb [signed-by=/usr/share/keyrings/nvidia-container-toolkit-keyring.gpg] https://#g' \
    | sudo tee /etc/apt/sources.list.d/nvidia-container-toolkit.list
sudo apt-get update
```
Install the NVIDIA Container Toolkit packages
```bash
sudo apt-get install -y nvidia-container-toolkit
```

#### Install with Yum or Dnf
Configure the repository
```bash
curl -s -L https://nvidia.github.io/libnvidia-container/stable/rpm/nvidia-container-toolkit.repo \
    | sudo tee /etc/yum.repos.d/nvidia-container-toolkit.repo
```
Install the NVIDIA Container Toolkit packages
```bash
sudo yum install -y nvidia-container-toolkit
```

Configure Docker to use Nvidia driver
```bash
sudo nvidia-ctk runtime configure --runtime=docker
sudo systemctl restart docker
```

To enable GPU in docker-compose, add the following under the `ollama` service in `docker-compose.yml`:
```yaml
deploy:
  resources:
    reservations:
      devices:
        - driver: nvidia
          count: all
          capabilities: [gpu]
```

### AMD GPU
To run Ollama using Docker with AMD GPUs, use the rocm tag and add the following under the `ollama` service in `docker-compose.yml`:
```yaml
image: ollama/ollama:rocm
devices:
  - /dev/kfd
  - /dev/dri
```

## Usage

You can interact with the model using the Ollama API or CLI.

Example with curl:
```bash
curl -X POST http://localhost:11434/api/generate -d '{
  "model": "custom-llm",
  "prompt": "Your question here"
}'
```

Or use the Ollama CLI if installed locally:
```bash
ollama run custom-llm
```

## Notes

- The model is small (1B parameters) for local use.
- The system prompt is embedded in the model for consistent behavior.
- Models are persisted in a Docker volume for faster subsequent starts.