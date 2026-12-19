head -c 65536 |
  stdbuf -oL iconv -c -f UTF-8 -t UTF-8 |
  LC_ALL=C sed -u -E 's/\x1b\[[0-9;?]*[A-Za-z]//g; s/[[:cntrl:]]//g'
