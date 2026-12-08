# The running kernel's amdgpu module, rebuilt alone with amdgpu-vm-explicit-sync.patch, to
# replace the stock one: no kernel rebuild. Used by boot.nix:
#
#   boot.extraModulePackages = [
#     (config.boot.kernelPackages.callPackage ./amdgpu-explicit-sync { })
#   ];
#
# It builds against the kernel's own build tree (kernel.dev) with the kernel's own compiler, so
# the module's version magic matches the kernel's. The module goes to `updates/`, and a depmod
# override names it, so it is the amdgpu that modprobe loads (the initrd's too, for early KMS).
# The patch is against Linux 7.3.5: another kernel version refuses to build (`broken`) rather
# than load a module patched for another driver.
{
  lib,
  stdenv,
  kernel,
  kernelModuleMakeFlags,
}:

let
  build = "${kernel.dev}/lib/modules/${kernel.modDirVersion}/build";
in
stdenv.mkDerivation {
  pname = "amdgpu-explicit-sync";
  inherit (kernel) version src;

  # Only the AMD driver tree and the header the patch touches, out of the kernel's tarball.
  unpackPhase = ''
    runHook preUnpack
    tar -xf "$src" --wildcards '*/drivers/gpu/drm/amd/*' '*/include/uapi/drm/amdgpu_drm.h'
    cd linux-*
    runHook postUnpack
  '';

  patches = [ ./amdgpu-vm-explicit-sync.patch ];

  # amdgpu_trace.h has its trace events included from the kernel's own include/trace
  # (TRACE_INCLUDE_PATH ../../drivers/gpu/drm/amd/amdgpu), and the build tree holds no AMD
  # sources: an include/trace of this tree is searched too, which leads back to them. The path
  # is spelled out here: a `$(PWD)` in a make variable is read again in each sub-make, elsewhere.
  postPatch = ''
    mkdir -p include/trace
    makeFlagsArray+=("KCFLAGS=-I$PWD/include/trace")
  '';

  nativeBuildInputs = kernel.moduleBuildDependencies;
  hardeningDisable = [
    "pic"
    "format"
  ];

  makeFlags = kernelModuleMakeFlags ++ [
    "-C"
    build
    "M=$(PWD)/drivers/gpu/drm/amd/amdgpu"
  ];
  buildFlags = [ "modules" ];

  installFlags = [
    "INSTALL_MOD_PATH=${placeholder "out"}"
    "INSTALL_MOD_DIR=updates"
    "INSTALL_MOD_STRIP=1"
    "DEPMOD=true"
  ];
  installTargets = [ "modules_install" ];

  postInstall = ''
    mkdir -p $out/etc/depmod.d
    echo "override amdgpu ${kernel.modDirVersion} updates" > $out/etc/depmod.d/amdgpu-explicit-sync.conf
  '';

  meta = {
    description = "amdgpu with AMDGPU_VM_EXPLICIT_SYNC v4 for VA replaces (RealVI, not upstream)";
    license = lib.licenses.gpl2Only;
    platforms = [ "x86_64-linux" ];
    broken = kernel.version != "7.3.5";
  };
}
