FROM ollama/ollama:latest

# Copy the Modelfile
COPY Modelfile /Modelfile

# Expose the port
EXPOSE 11434

# Override entrypoint and start Ollama properly
ENTRYPOINT []
CMD ["/bin/bash", "-c", "ollama serve & sleep 5 && ollama pull llama3.2:1b && ollama create custom-llm -f /Modelfile || true && wait"]