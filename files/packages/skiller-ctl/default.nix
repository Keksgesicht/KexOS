{ stdenv, lib, fetchFromGitHub, pkg-config, libusb1 }:

stdenv.mkDerivation {
  pname = "skiller-ctl";
  version = "unstable-sgk5";

  src = fetchFromGitHub {
    owner = "anyc";
    repo = "skiller-ctl";
    rev = "47960f7c71fdf58e1be1efc7cd4bf2882a2db99a";
    hash = "sha256-GYnaMgh3hChjdi9YYAh45A1tkAfGhUtULPHoOvCFsKw=";
  };

  # support for the SKILLER SGK5 [1017:a002]
  patches = [ ./sgk5.patch ];

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [ libusb1 ];
  makeFlags = [ "prefix=$(out)" ];

  meta = {
    description = "Control the LEDs and macro keys of Sharkoon Skiller keyboards";
    homepage = "https://github.com/anyc/skiller-ctl";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
    mainProgram = "skiller-ctl";
  };
}
