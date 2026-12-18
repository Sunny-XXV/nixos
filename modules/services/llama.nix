{
  lib,
  options,
  pkgs,
  ...
}:
let
  isDarwin = options ? launchd;
  isLinux = options ? systemd;

  stateDir = "/var/lib/llama-cpp";
  modelName = "Qwen3-ASR-0.6B-Q8_0";
  modelDir = "${stateDir}/models/${modelName}";
  modelFile = "${modelDir}/${modelName}.gguf";
  mmprojFile = "${modelDir}/mmproj-${modelName}.gguf";

  settings = {
    host = "0.0.0.0";
    port = 9931;
    model = modelFile;
    mmproj = mmprojFile;
    device = "none";
    ctx-size = 8192;
    parallel = 1;
    flash-attn = "on";
    slot-prompt-similarity = 0.01;
    sleep-idle-seconds = 300;
    no-ui = true;
  };

  cliArgs = lib.cli.toCommandLine (optionName: {
    option =
      if lib.hasPrefix "-" optionName then
        optionName
      else if builtins.stringLength optionName > 1 then
        "--${optionName}"
      else
        "-${optionName}";
    sep = null;
    explicitBool = false;
    formatArg = lib.generators.mkValueStringDefault { };
  }) settings;

  llamaPackage = pkgs.llama-cpp.overrideAttrs (
    finalAttrs: previousAttrs: {
      version = "1.2.0";
      src = pkgs.fetchFromGitHub {
        owner = "ggml-org";
        repo = "llama.cpp";
        tag = "v${finalAttrs.version}";
        hash = "sha256-lXTHl74vx6vzPJnHvajH0CCKd9y0rUM7KJZzZm7UmmM=";
      };

      nativeBuildInputs = builtins.filter (
        drv:
        !(builtins.elem drv [
          pkgs.nodejs
          pkgs.nodejs_latest
          pkgs.npmHooks.npmConfigHook
        ])
      ) previousAttrs.nativeBuildInputs;

      npmDeps = null;
      preConfigure = "";
      cmakeFlags = (previousAttrs.cmakeFlags or [ ]) ++ [
        (lib.cmakeBool "LLAMA_BUILD_UI" false)
        (lib.cmakeBool "LLAMA_USE_PREBUILT_UI" false)
      ];
    }
  );
in
{
  config = lib.mkMerge [
    {
      environment.systemPackages = [ llamaPackage ];
    }
    (lib.optionalAttrs isLinux {
      services.llama-cpp = {
        enable = true;
        package = llamaPackage;
        inherit settings;
      };

      systemd.services.llama-cpp.unitConfig.ConditionPathExists = [
        modelFile
        mmprojFile
      ];
    })
    (lib.optionalAttrs isDarwin {
      launchd.daemons.llama-cpp = {
        script = ''
          test -r "${modelFile}" -a -r "${mmprojFile}" || exit 0
          exec ${lib.escapeShellArgs ([ (lib.getExe' llamaPackage "llama-server") ] ++ cliArgs)}
        '';
        serviceConfig = {
          RunAtLoad = true;
          KeepAlive = true;
          ProcessType = "Interactive";
          ThrottleInterval = 10;
          WorkingDirectory = stateDir;
          StandardOutPath = "/Library/Logs/llama-cpp.log";
          StandardErrorPath = "/Library/Logs/llama-cpp.log";
        };
      };
    })
  ];
}
