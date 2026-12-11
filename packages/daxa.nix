{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  python3,
  git,
  libllvm,
  vulkan-headers,
  vulkan-loader,
  vulkan-tools,
  vulkan-validation-layers,
  vulkan-tools-lunarg,
  vulkan-memory-allocator,
  spirv-tools,
  glslang,
  wayland-scanner,
  wayland,
  libxkbcommon,
  libffi,
  gfxreconstruct,
  #sdl3,
  glfw,
}:
stdenv.mkDerivation rec {
  pname = "daxa";
  version = "3.6";

  dontStrip = true;
  cmakeBuildType = "RelWithDebInfo";

  src = fetchFromGitHub {
    owner = "loopunit";
    repo = "Daxa";
    rev = "e273705c29063ee1b410df704a0ea260e6f7d426";
    sha256 = "sha256-eQY6KLRzmLY9QRMu8je0mRDo6WREKiCFa1JpYmlE6Cw=";
  };

  imgui = fetchFromGitHub {
    owner = "ocornut";
    repo = "imgui";
    rev = "v1.92.6-docking";
    sha256 = "sha256-aX75PGnxTCFHHbEINFF2CfQcRUqJ02OHVRTmfI8z0ng=";
  };

  patches = [
  ];

  nativeBuildInputs = [
    cmake
    pkg-config
    python3
    git
    libllvm
    vulkan-headers
    vulkan-loader
    vulkan-tools
    vulkan-validation-layers
    vulkan-tools-lunarg
    vulkan-memory-allocator
    spirv-tools
    glslang

    wayland-scanner
    wayland
    libxkbcommon
    libffi

    gfxreconstruct

    #sdl3
    glfw
  ];

  cmakeFlags = [
    "-DCMAKE_MODULE_PATH=./cmake/modules"
    "-DCMAKE_TOOLCHAIN_FILE=./cmake/toolchains/gcc-x86_64-linux-gnu.cmake"
    "-DDAXA_ENABLE_UTILS_FSR2=false"
    "-DDAXA_ENABLE_UTILS_IMGUI=true"
    "-DDAXA_ENABLE_UTILS_MEM=true"
    "-DDAXA_ENABLE_UTILS_PIPELINE_MANAGER_GLSLANG=true"
    "-DDAXA_ENABLE_UTILS_PIPELINE_MANAGER_SLANG=false"
    "-DDAXA_ENABLE_UTILS_PIPELINE_MANAGER_SPIRV_VALIDATION=false"
    "-DDAXA_ENABLE_UTILS_TASK_GRAPH=true"
    "-DDAXA_ENABLE_TESTS=false"
    "-DDAXA_ENABLE_TOOLS=false"
    "-DDAXA_ENABLE_STATIC_ANALYSIS=false"
    "-DDAXA_FORCE_WAYLAND=true"
    "-DDAXA_ENABLE_SDL3=false"
    "-DDAXA_ENABLE_GLFW=true"
    "-DDAXA_ENABLE_INSTALL=true"
    "-DALLOW_EXTERNAL_SPIRV_TOOLS=true"
    "-DFETCHCONTENT_SOURCE_DIR_IMGUI=${imgui}"
  ];

  VULKAN_SDK = "${vulkan-headers}";
  VK_LAYER_PATH = "${vulkan-validation-layers}/share/vulkan/explicit_layer.d";

  outputs = [
    "out"
  ];

  meta = with lib; {
    homepage = "https://daxa.dev/";
    description = "Daxa GPU abstraction library";
    license = licenses.mit;
  };
}
