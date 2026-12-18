{
  pkgs,
  lib,
  config,
  inputs,
  ...
}:
{
  config = {
    overlays = [
      (final: prev: {
        dontStrip = true;
        separateDebugInfo = true;

        clan-cli = inputs.clan-core.packages.${prev.stdenv.hostPlatform.system}.clan-cli;
        qpakman = final.callPackage ./packages/qpakman.nix { };
        ericw-tools = final.callPackage ./packages/ericw-tools.nix { };
        librequake = final.callPackage ./packages/librequake.nix { };
        glslang = final.callPackage ./packages/glslang.nix { };
        wasted-hvcc = final.callPackage ./packages/wasted-hvcc.nix { };
        daxa = final.callPackage ./packages/daxa.nix { };
        nographicsapi = final.callPackage ./packages/nographicsapi.nix { };
      })
    ];

    profiles = {
      cpp_meson = {
        module =
          { config, ... }:
          let
            llvm = pkgs.llvmPackages;
            customStdenv = llvm.libcxxStdenv;
            cc = customStdenv.cc;
            bintools = cc.bintools;

            # Helper to read nix-support flag files if they exist
            readFlags =
              path: if builtins.pathExists path then lib.strings.trim (builtins.readFile path) else "";

            # Nix wrapper suffix (e.g., x86_64_unknown_linux_gnu)
            suffix = lib.replaceStrings [ "-" ] [ "_" ] pkgs.stdenv.targetPlatform.config;

            # Filter out compiler-only flags (-stdlib=...) that ld.bfd/lld reject if passed directly
            rawLdFlags = lib.concatStringsSep " " [
              (readFlags "${cc}/nix-support/cc-ldflags")
              (readFlags "${cc}/nix-support/libcxx-ldflags")
              (readFlags "${bintools}/nix-support/libc-ldflags")
              (readFlags "${bintools}/nix-support/libc-ldflags-before")
            ];
            cleanLdFlags = builtins.replaceStrings [ "-stdlib=libc++" ] [ "" ] rawLdFlags;
          in
          {
            stdenv = customStdenv;

            languages.c.enable = true;

            packages = [
              pkgs.python3
              pkgs.meson
              pkgs.cmake
              pkgs.ninja
              pkgs.pkg-config
              llvm.clang-tools
              llvm.lld

            ];

            env = {
              CC = "${cc}/bin/clang";
              CXX = "${cc}/bin/clang++";

              "NIX_CC_WRAPPER_TARGET_HOST_${suffix}" = "1";
              "NIX_BINTOOLS_WRAPPER_TARGET_HOST_${suffix}" = "1";

              NIX_CFLAGS_COMPILE = lib.concatStringsSep " " [
                (readFlags "${cc}/nix-support/cc-cflags")
                (readFlags "${cc}/nix-support/libcxx-cxxflags")
                (readFlags "${cc}/nix-support/libc-cflags")
              ];

              NIX_LDFLAGS = cleanLdFlags;

              CMAKE_GENERATOR = "Ninja";
              CMAKE_EXPORT_COMPILE_COMMANDS = "ON";
              PROJECT_ROOT = lib.toString config.devenv.root;
            };
          };
      };

      mesa = {
        module = { config, ... }: {
          packages = [
            pkgs.mesa
          ];
        };
      };

      opengl = {
        extends = [
          "mesa"
        ];
        module = { config, ... }: {
          packages = [
            pkgs.libGL
            pkgs.libGLX
          ];
        };
      };

      vulkan = {
        extends = [
          "mesa"
        ];
        module = { config, ... }: {
          packages = [
            pkgs.vulkan-headers
            pkgs.vulkan-loader
            pkgs.vulkan-tools
            pkgs.vulkan-validation-layers
            pkgs.vulkan-tools-lunarg
            pkgs.vulkan-memory-allocator
          ];
        };
      };

      wayland = {
        extends = [
        ];
        module = { config, ... }: {
          packages = [
            pkgs.wayland-scanner
            pkgs.wayland-protocols
            pkgs.wayland

            pkgs.libxkbcommon
            pkgs.libffi
          ];
        };
      };

      sdl2 = {
        extends = [
        ];
        module = { config, ... }: {
          packages = [
            pkgs.sdl2-compat
          ];
        };
      };

      sdl3 = {
        extends = [
        ];
        module = { config, ... }: {
          packages = [
            pkgs.sdl3
          ];
        };
      };

      glfw = {
        extends = [
        ];
        module = { config, ... }: {
          packages = [
            pkgs.glfw
          ];
        };
      };

      cpp_cmake.module =
        { config, ... }:
        let
          llvm = pkgs.llvmPackages;
          customStdenv = llvm.libcxxStdenv;
          cc = customStdenv.cc;
          bintools = cc.bintools;

          # Helper to read nix-support flag files if they exist
          readFlags =
            path: if builtins.pathExists path then lib.strings.trim (builtins.readFile path) else "";

          # Nix wrapper suffix (e.g., x86_64_unknown_linux_gnu)
          suffix = lib.replaceStrings [ "-" ] [ "_" ] pkgs.stdenv.targetPlatform.config;

          # Filter out compiler-only flags (-stdlib=...) that ld.bfd/lld reject if passed directly
          rawLdFlags = lib.concatStringsSep " " [
            (readFlags "${cc}/nix-support/cc-ldflags")
            (readFlags "${cc}/nix-support/libcxx-ldflags")
            (readFlags "${bintools}/nix-support/libc-ldflags")
            (readFlags "${bintools}/nix-support/libc-ldflags-before")
          ];
          cleanLdFlags = builtins.replaceStrings [ "-stdlib=libc++" ] [ "" ] rawLdFlags;
        in
        {
          stdenv = customStdenv;

          languages.c.enable = true;

          env = {
            CC = "${cc}/bin/clang";
            CXX = "${cc}/bin/clang++";

            "NIX_CC_WRAPPER_TARGET_HOST_${suffix}" = "1";
            "NIX_BINTOOLS_WRAPPER_TARGET_HOST_${suffix}" = "1";

            NIX_CFLAGS_COMPILE = lib.concatStringsSep " " [
              (readFlags "${cc}/nix-support/cc-cflags")
              (readFlags "${cc}/nix-support/libcxx-cxxflags")
              (readFlags "${cc}/nix-support/libc-cflags")
            ];

            NIX_LDFLAGS = cleanLdFlags;

            CMAKE_GENERATOR = "Ninja";
            CMAKE_EXPORT_COMPILE_COMMANDS = "ON";
            PROJECT_ROOT = lib.toString config.devenv.root;
          };

          packages = [
            pkgs.python3
            pkgs.cmake
            pkgs.ninja
          ];
        };

      quux = {
        extends = [
          "cpp_meson"
          "mesa"
          "wayland"
          "vulkan"
          "sdl3"
        ];
        module =
          { config, ... }:
          let
            vsCodeTasks = [
            ];
            vsCodeLaunchInputs = [
            ];
            vsCodeLaunchConfigurations = [
              {
                "name" = "(lldb) quux";
                "type" = "lldb";
                "request" = "launch";
                "envFile" = "\${workspaceFolder}/builddir/meson-vscode.env";
                "program" = "\${workspaceFolder}/builddir/quux";
                "args" = [
                  "-basedir"
                  "${pkgs.librequake}"
                ];
                "stopAtEntry" = false;
                "cwd" = "\${workspaceFolder}/builddir";
                "environment" = [ ];
                "externalConsole" = false;
                "MIMode" = "lldb";
              }
            ];

            c_cpp_configurations = [
              {
                "name" = "Linux";
                "compileCommands" = "\${workspaceFolder}/builddir/compile_commands.json";
                "intelliSenseMode" = "linux-clang-x64";
              }
            ];

            devenvScripts = {
            };

            devenvTasks = {
              "vscode:ensure-path" = {
                exec = ''
                  #bash
                  mkdir -p .vscode
                '';
                after = [ "devenv:enterShell" ];
              };
              "vscode:write-tasks" = {
                exec = ''
                  echo $DEVENV_TASK_INPUT > .vscode/tasks.json
                '';
                input = {
                  "version" = "2.0.0";
                  "tasks" = vsCodeTasks;
                };
                after = [ "vscode:ensure-path" ];
              };
              "vscode:write-launch" = {
                exec = ''
                  echo $DEVENV_TASK_INPUT > .vscode/launch.json
                '';
                input = {
                  "version" = "2.0.0";
                  "configurations" = vsCodeLaunchConfigurations;
                };
                after = [ "vscode:ensure-path" ];
              };
              "vscode:write-c_cpp_properties" = {
                exec = ''
                  echo $DEVENV_TASK_INPUT > .vscode/c_cpp_properties.json
                '';
                input = {
                  "version" = "4.0.0";
                  "configurations" = c_cpp_configurations;
                };
                after = [ "vscode:ensure-path" ];
              };
            };
          in
          {
            packages = [
              pkgs.shader-slang
              pkgs.spirv-tools
            ];

            tasks = devenvTasks;
            scripts = devenvScripts;
          };
      };

      ironwail = {
        extends = [
          "cpp_meson"
          "opengl"
          "sdl2"
        ];
        module =
          { config, ... }:
          let
            vsCodeTasks = [
            ];
            vsCodeLaunchConfigurations = [
              {
                "name" = "(lldb) ironwail";
                "type" = "lldb";
                "request" = "launch";
                "envFile" = "\${workspaceFolder}/builddir/meson-vscode.env";
                "program" = "\${workspaceFolder}/builddir/Quake/ironwail";
                "args" = [
                  "-basedir"
                  "${pkgs.librequake}"
                ];
                "stopAtEntry" = false;
                "cwd" = "\${fileDirname}";
                "environment" = [ ];
                "externalConsole" = false;
                "MIMode" = "lldb";
                #"setupCommands" = [
                #  {
                #    "description" = "Enable pretty-printing for gdb";
                #    "text" = "-enable-pretty-printing";
                #    "ignoreFailures" = true;
                #  }
                #  {
                #    "description" = "Set Disassembly Flavor to Intel";
                #    "text" = "-gdb-set disassembly-flavor intel";
                #    "ignoreFailures" = true;
                #  }
                #];
              }
            ];

            c_cpp_configurations = [
              {
                "name" = "Linux";
                "compileCommands" = "\${workspaceFolder}/builddir/compile_commands.json";
                "intelliSenseMode" = "linux-clang-x64";
              }
            ];

            devenvScripts = {
            };

            devenvTasks = {
              "vscode:ensure-path" = {
                exec = ''
                  #bash
                  mkdir -p .vscode
                '';
                after = [ "devenv:enterShell" ];
              };
              "vscode:write-tasks" = {
                exec = ''
                  echo $DEVENV_TASK_INPUT > .vscode/tasks.json
                '';
                input = {
                  "version" = "2.0.0";
                  "tasks" = vsCodeTasks;
                };
                after = [ "vscode:ensure-path" ];
              };
              "vscode:write-launch" = {
                exec = ''
                  echo $DEVENV_TASK_INPUT > .vscode/launch.json
                '';
                input = {
                  "version" = "2.0.0";
                  "configurations" = vsCodeLaunchConfigurations;
                };
                after = [ "vscode:ensure-path" ];
              };
              "vscode:write-c_cpp_properties" = {
                exec = ''
                  echo $DEVENV_TASK_INPUT > .vscode/c_cpp_properties.json
                '';
                input = {
                  "version" = "4.0.0";
                  "configurations" = c_cpp_configurations;
                };
                after = [ "vscode:ensure-path" ];
              };
            };
          in
          {
            packages = [
              pkgs.doxygen
              pkgs.shader-slang
              pkgs.gfxreconstruct
              pkgs.librequake
            ];

            tasks = devenvTasks;
            scripts = devenvScripts;
          };
      };

      daxa = {
        extends = [
          "cpp_cmake"
          "mesa"
          "wayland"
          "vulkan"
          "glfw"
        ];
        module =
          { config, ... }:
          let
            vsCodeTasks = [
            ];
            vsCodeLaunchInputs = [
            ];
            vsCodeLaunchConfigurations = [
              {
                "name" = "Debug Active CMake Target";
                "type" = "lldb";
                "request" = "launch";
                "program" = "\${command:cmake.launchTargetPath}";
                "cwd" = "\${command:cmake.getLaunchTargetDirectory}";
                "MIMode" = "lldb";
              }
            ];

            c_cpp_configurations = [
              {
                "name" = "Linux";
                "configurationProvider" = "ms-vscode.cmake-tools";
                "intelliSenseMode" = "linux-clang-x64";
              }
            ];

            devenvScripts = {
            };

            devenvTasks = {
              "vscode:ensure-path" = {
                exec = ''
                  #bash
                  mkdir -p .vscode
                '';
                after = [ "devenv:enterShell" ];
              };
              "vscode:write-tasks" = {
                exec = ''
                  echo $DEVENV_TASK_INPUT > .vscode/tasks.json
                '';
                input = {
                  "version" = "2.0.0";
                  "tasks" = vsCodeTasks;
                };
                after = [ "vscode:ensure-path" ];
              };
              "vscode:write-launch" = {
                exec = ''
                  echo $DEVENV_TASK_INPUT > .vscode/launch.json
                '';
                input = {
                  "version" = "2.0.0";
                  "inputs" = vsCodeLaunchInputs;
                  "configurations" = vsCodeLaunchConfigurations;
                };
                after = [ "vscode:ensure-path" ];
              };
              "vscode:write-c_cpp_properties" = {
                exec = ''
                  echo $DEVENV_TASK_INPUT > .vscode/c_cpp_properties.json
                '';
                input = {
                  "version" = "4.0.0";
                  "configurations" = c_cpp_configurations;
                };
                after = [ "vscode:ensure-path" ];
              };
            };
          in
          {
            packages = [
              pkgs.glslang
              pkgs.shader-slang
              pkgs.gfxreconstruct
            ];

            tasks = devenvTasks;
            scripts = devenvScripts;
          };
      };

      nographicsapi = {
        extends = [
          "cpp_cmake"
          "mesa"
          "wayland"
          "vulkan"
        ];
        module =
          { config, ... }:
          let
            vsCodeTasks = [
            ];
            vsCodeLaunchInputs = [
            ];
            vsCodeLaunchConfigurations = [
              {
                "name" = "Debug Active CMake Target";
                "type" = "lldb";
                "request" = "launch";
                "program" = "\${command:cmake.launchTargetPath}";
                "cwd" = "\${command:cmake.getLaunchTargetDirectory}";
                "MIMode" = "lldb";
              }
            ];

            c_cpp_configurations = [
              {
                "name" = "Linux";
                "configurationProvider" = "ms-vscode.cmake-tools";
                "intelliSenseMode" = "linux-clang-x64";
              }
            ];

            devenvScripts = {
            };

            devenvTasks = {
              "vscode:ensure-path" = {
                exec = ''
                  #bash
                  mkdir -p .vscode
                '';
                after = [ "devenv:enterShell" ];
              };
              "vscode:write-tasks" = {
                exec = ''
                  echo $DEVENV_TASK_INPUT > .vscode/tasks.json
                '';
                input = {
                  "version" = "2.0.0";
                  "tasks" = vsCodeTasks;
                };
                after = [ "vscode:ensure-path" ];
              };
              "vscode:write-launch" = {
                exec = ''
                  echo $DEVENV_TASK_INPUT > .vscode/launch.json
                '';
                input = {
                  "version" = "2.0.0";
                  "inputs" = vsCodeLaunchInputs;
                  "configurations" = vsCodeLaunchConfigurations;
                };
                after = [ "vscode:ensure-path" ];
              };
              "vscode:write-c_cpp_properties" = {
                exec = ''
                  echo $DEVENV_TASK_INPUT > .vscode/c_cpp_properties.json
                '';
                input = {
                  "version" = "4.0.0";
                  "configurations" = c_cpp_configurations;
                };
                after = [ "vscode:ensure-path" ];
              };
            };
          in
          {
            packages = [
              pkgs.glslang
              pkgs.shader-slang
              pkgs.gfxreconstruct
            ];

            tasks = devenvTasks;
            scripts = devenvScripts;
          };
      };

      clan.module =
        { config, ... }:
        let
          clanInventory = builtins.fromJSON (lib.readFile (config.devenv.root + "/inventory.json"));
          domains = import (config.devenv.root + "/domains.nix");

          toMachineUpdateVSCodeTask = machine-name: _: {
            label = "Update ${machine-name}";
            type = "shell";
            command = "clan machines update ${machine-name} --upload-inputs --build-host localhost";
            problemMatcher = [ ];
          };

          vsCodeTasks = [
            {
              label = "Check flake";
              type = "shell";
              command = "nix flake check";
              problemMatcher = [ ];
            }
            {
              label = "Update local";
              type = "shell";
              command = "clan machines update $(hostname) --target-host root@localhost";
              problemMatcher = [ ];
            }
          ];

          toClanMachineUpdateTask = machine-name: _: {
            name = "clan:update-${machine-name}";
            value = {
              exec = "clan machines update ${machine-name} --upload-inputs --build-host localhost";
              wantedBy = [ "clan:update-all" ];
            };
          };

          devenvTasks = {
            "clan:update-all" = {
              exec = "";
            };
            "clan:flake-check" = {
              exec = "nix flake check";
            };
          }
          // (lib.listToAttrs (lib.mapAttrsToList toClanMachineUpdateTask clanInventory.machines))
          // {
            "vscode:ensure-path" = {
              exec = ''
                #bash
                mkdir -p .vscode
              '';
              after = [ "devenv:enterShell" ];
            };
            "vscode:write-clan-tasks" = {
              exec = ''
                echo $DEVENV_TASK_INPUT > .vscode/tasks.json
              '';
              input = {
                "version" = "2.0.0";
                "tasks" = (lib.mapAttrsToList toMachineUpdateVSCodeTask clanInventory.machines) ++ vsCodeTasks;
              };
              after = [ "vscode:ensure-path" ];
            };
            "vscode:write-clan-settings" = {
              exec = ''
                #bash
                if [ ! -f .vscode/settings.json ]; then echo '{}' > .vscode/settings.json; fi

                ${pkgs.jq}/bin/jq \
                  --arg formatterPath "${pkgs.lib.getExe pkgs.nixfmt}" \
                  --arg serverPath "${pkgs.lib.getExe pkgs.nixd}" \
                  '.["nix.formatterPath"] = $formatterPath
                  | .["nix.serverPath"] = $serverPath
                  | .["nix.serverSettings.nil.formatting.command"] = $formatterPath
                  | .["nix.serverSettings.nixd.formatting.command"] = $formatterPath
                  ' \
                  .vscode/settings.json > .vscode/settings.json.tmp \
                  && mv .vscode/settings.json.tmp .vscode/settings.json
              '';
              after = [ "vscode:ensure-path" ];
            };
          };

          devenvScripts = {
            "clan-install" = {
              exec = ''
                if [ -z "$1" ]; then
                  echo "Missing machine argument"
                  exit 1
                fi
                clan machines install $1 --target-host root@lu-installer.${domains.flake.domains.mgmt} --build-on local
              '';
            };
            "clan-flash-installer" = {
              exec = ''
                if [ -z "$1" ]; then
                  echo "Missing device argument"
                  exit 1
                fi
                clan flash write --flake . --ssh-pubkey $HOME/.ssh/id_ed25519.pub --keymap us --language en_US.UTF-8 --disk main $1 lu-installer
              '';
            };
          };
        in
        {
          overlays = [
            (final: prev: {
              clan-cli = inputs.clan-core.packages.${prev.stdenv.hostPlatform.system}.clan-cli;
            })
          ];

          env.CLANMGMTDOMAIN = "${domains.flake.domains.mgmt}";

          packages = [
            pkgs.clan-cli
            pkgs.git
            pkgs.hcloud
            pkgs.sops
            pkgs.ssh-to-age
            pkgs.age
            pkgs.mc
            pkgs.just
            pkgs.passage
            pkgs.pass
            pkgs.nix-tree
            pkgs.openssl
            pkgs.jq
            pkgs.yq-go
            pkgs.nixd
            pkgs.nixfmt
          ];

          languages.nix.enable = true;
          languages.nix.lsp.enable = true;
          languages.nix.lsp.package = pkgs.nixd;

          tasks = devenvTasks;
          scripts = devenvScripts;
        };
    };
  };
}
