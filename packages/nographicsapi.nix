{
  lib,
  stdenv,
  fetchFromGitHub,
  pkg-config,
  cmake,
  ninja,
  python3,
  git,
  vulkan-headers,
  vulkan-loader,
  vulkan-tools,
  vulkan-validation-layers,
  vulkan-tools-lunarg,
  vulkan-memory-allocator,
  sdl3,
  glslang,
  shader-slang,
  gfxreconstruct,
}:
stdenv.mkDerivation rec {
  pname = "NoGraphicsAPI";
  version = "0.1";

  dontStrip = true;
  cmakeBuildType = "RelWithDebInfo";

  src = fetchFromGitHub {
    owner = "loopunit";
    repo = "NoGraphicsAPI";
    rev = "2d42156f425635ade445d8620cbc9a9cb62a8bbd";
    sha256 = "sha256-4s98YXbY3hlfTsj9nRaszzj1u28sfzQiV0WFr9AN3cM=";
  };

  patches = [
  ];

  nativeBuildInputs = [
    python3
    cmake
    ninja
    pkg-config
    git
    vulkan-headers
    vulkan-loader
    vulkan-tools
    vulkan-validation-layers
    vulkan-tools-lunarg
    vulkan-memory-allocator
    sdl3
    glslang
    shader-slang
    gfxreconstruct
  ];

  cmakeFlags = [
    "-DCMAKE_MODULE_PATH=./cmake/modules"
    "-DCMAKE_TOOLCHAIN_FILE=./cmake/toolchains/clang-x86_64-linux-gnu.cmake"
    "-DNOGRAPHICSAPI_BUILD_EXAMPLES=false"
    "-DNOGRAPHICSAPI_BUILD_TESTS=false"
  ];

  VULKAN_SDK = "${vulkan-headers}";
  VK_LAYER_PATH = "${vulkan-validation-layers}/share/vulkan/explicit_layer.d";

  outputs = [
    "out"
  ];

  meta = with lib; {
    homepage = "https://www.sebastianaaltonen.com/blog/no-graphics-api";
    description = "NoGraphicsAPI";
    license = licenses.mit;
  };
}
