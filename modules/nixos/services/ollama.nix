{ pkgs, ... }:

{
  services.ollama = {
    enable = true;
    host = "127.0.0.1";
    port = 11434;
    environmentVariables = {
      # OpenCode, unlike Pluto's old driver, names no context: Ollama would cut a long prompt to the
      # 4096 tokens it gives a card of this size, its instructions first.
      OLLAMA_CONTEXT_LENGTH    = "131072";
      OLLAMA_KV_CACHE_TYPE     = "q8_0";
      OLLAMA_NUM_PARALLEL      = "1";
      OLLAMA_MAX_LOADED_MODELS = "1";
      OLLAMA_KEEP_ALIVE        = "30m";
      OLLAMA_NUM_BATCH         = "512";
    };
    package = pkgs.ollama-rocm;
  };
}
