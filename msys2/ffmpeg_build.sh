#!/usr/bin/env bash

cd $1

./configure --enable-gpl --enable-nonfree --enable-libfdk_aac --enable-libx264 --enable-libx265 --enable-libtheora --enable-libvorbis --enable-libopus --enable-libmp3lame --enable-libaom --enable-libvpx --enable-libsvtav1 --enable-version3 --prefix=/ucrt64 --enable-static --disable-shared --disable-autodetect --extra-cflags="-I/ucrt64/include" --extra-ldflags="-L/ucrt64/lib"

