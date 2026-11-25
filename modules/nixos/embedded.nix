# Embedded development: serial access to dev boards (ESP32 etc. on
# /dev/ttyACM*, /dev/ttyUSB*) and Digilent WaveForms for the Analog Discovery 2.
{ inputs, lib, ... }:

{
  # Installs waveforms (GUI, dwfcmd, SDK libdwf) and adept2-runtime, adds
  # Digilent's udev rules (uaccess + detaching ftdi_sio), and the plugdev group
  imports = [ inputs.waveforms.nixosModules.default ];

  # Fixes for waveforms-flake's adept2-runtime, which omits parts of the .deb:
  # - its udev rule runs $out/lib/udev/dftdrvdtch, which is never installed,
  #   so the udev-rules check fails the build (postFixup patchelfs it)
  # - the data dir (FX2/FX3 firmware images, jtscdvclist.txt) and the
  #   DigilentDataPath key are missing, so DPCOMM init fails ("USBC::FInit()
  #   failed to get firmware image path", ERC 3090) and no device enumerates
  nixpkgs.overlays = lib.mkAfter [
    (final: prev: {
      adept2-runtime = prev.adept2-runtime.overrideAttrs (old: {
        postInstall = (old.postInstall or "") + ''
          install -Dm755 usr/lib/udev/dftdrvdtch $out/lib/udev/dftdrvdtch
          mkdir -p $out/share/digilent/adept
          cp -a usr/share/digilent/adept/data $out/share/digilent/adept/
          echo "DigilentDataPath=$out/share/digilent/adept/data" >> $out/etc/digilent-adept.conf
        '';
      });
    })
  ];

  users.users.dylandy.extraGroups = [ "dialout" "plugdev" ];
}
