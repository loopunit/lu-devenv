{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  vulkan-headers,
  libpng,
  zlib,
}:
stdenv.mkDerivation {
  pname = "vulkanmemoryallocator";
  version = "3.5.0";

  src = fetchFromGitHub {
    owner = "GPUOpen-LibrariesAndSDKs";
    repo = "VulkanMemoryAllocator";
    rev = "v3.5.0";
    sha256 = "sha256-0Y2kxlJHR+jyOaVdfYLJmyYhfy8f4WWyZCzt4U1DTP1=";
    fetchSubmodules = true;
  };

  nativeBuildInputs = [
    cmake
    vulkan-headers
  ];

  buildInputs = [
  ];

  cmakeFlags = [
    "-DENABLE_HLSL=false"
    "-DENABLE_GLSLANG_BINARIES=false"
    "-DENABLE_SPVREMAPPER=false"
    "-DGLSLANG_TESTS=false"
    "-DALLOW_EXTERNAL_SPIRV_TOOLS=true"
  ];

  meta = with lib; {
    homepage = "https://gpuopen.com/vulkan-memory-allocator/";
    description = "Vulkan memory allocator";
    license = licenses.mit;
    maintainers = [ ];
    mainProgram = "vulkanmemoryallocator";
    platforms = lib.platforms.unix ++ lib.platforms.windows;
  };
}
