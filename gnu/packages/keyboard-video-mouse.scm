;;; GNU Guix --- Functional package management for GNU
;;; Copyright © 2025 Mazin Alhaddad <mazin@getstate.dev>
;;;
;;; This file is part of GNU Guix.
;;;
;;; GNU Guix is free software; you can redistribute it and/or modify it
;;; under the terms of the GNU General Public License as published by
;;; the Free Software Foundation; either version 3 of the License, or (at
;;; your option) any later version.
;;;
;;; GNU Guix is distributed in the hope that it will be useful, but
;;; WITHOUT ANY WARRANTY; without even the implied warranty of
;;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;;; GNU General Public License for more details.
;;;
;;; You should have received a copy of the GNU General Public License
;;; along with GNU Guix.  If not, see <http://www.gnu.org/licenses/>.

(define-module (gnu packages keyboard-video-mouse)
  #:use-module ((guix licenses)
                #:prefix license:)
  #:use-module (guix utils)
  #:use-module (guix packages)
  #:use-module (guix git-download)
  #:use-module (guix gexp)
  #:use-module (guix build-system qt)
  #:use-module (gnu packages)
  #:use-module (gnu packages xml)
  #:use-module (gnu packages ninja)
  #:use-module (gnu packages gnome)
  #:use-module (gnu packages xorg)
  #:use-module (gnu packages cpp)
  #:use-module (gnu packages documentation)
  #:use-module (gnu packages gl)
  #:use-module (gnu packages glib)
  #:use-module (gnu packages xdisorg)
  #:use-module (gnu packages check)
  #:use-module (gnu packages qt)
  #:use-module (gnu packages vulkan)
  #:use-module (gnu packages freedesktop)
  #:use-module (gnu packages compression)
  #:use-module (gnu packages pkg-config)
  #:use-module (gnu packages ssh)
  #:use-module (gnu packages tls)
  #:use-module (gnu packages web))

(define-public deskflow
  (package
    (name "deskflow")
    (version "1.22.0")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/deskflow/deskflow")
             (commit (string-append "v" version))
             (recursive? #t)))
       (file-name (git-file-name name version))
       (sha256
        (base32 "1ahyjvm29gnqxmqra68gxbnpqzq9384c09z43jyvkzk9l15h4l99"))))
    (build-system qt-build-system)
    (arguments
     (list
      #:phases
      #~(modify-phases %standard-phases
          (replace 'check
            (lambda* (#:key tests? #:allow-other-keys)
              (when tests?
                (invoke "./bin/legacytests"))))
          (add-after 'unpack 'patch-paths
            (lambda _
              (substitute* "src/lib/deskflow/unix/AppUtilUnix.cpp"
                (("/usr/share/X11/xkb/rules/evdev.xml")
                 #$(file-append xkeyboard-config
                                "/share/X11/xkb/rules/evdev.xml")))
              (substitute* "deploy/linux/deploy.cmake"
                (("message\\(FATAL_ERROR \"Unable to read file /etc/os-release\"\\)")
                 "set(RELEASE_FILE_CONTENTS \"\")")))))))
    (inputs (list qtbase
                  qttranslations
                  qtsvg
                  qtwayland
                  hicolor-icon-theme
                  openssl-3.0
                  libx11
                  libxtst
                  libxinerama
                  libxrandr
                  libxkbcommon
                  libxkbfile
                  tomlplusplus
                  libportal
                  cli11
                  libei
                  libxi
                  pugixml
                  wayland
                  libsm
                  libice))
    (native-inputs (list ninja
                         doxygen
                         pkg-config
                         googletest
                         sysprof
                         glib
                         wayland-protocols
                         vulkan-headers))
    (synopsis "Keyboard Video Mouse switch software")
    (description
     "@code{Deskflow} is a free and open source keyboard and mouse sharing app.
     Use the keyboard, mouse, or trackpad of one computer to control nearby
     computers, and work between them.  TLS encryption is enabled by default.
     Wayland is supported.  Clipboard sharing is supported")
    (home-page "https://github.com/deskflow/deskflow")
    (license license:gpl2)))
