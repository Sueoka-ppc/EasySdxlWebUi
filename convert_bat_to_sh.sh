
#!/bin/bash
find . -type f -name "*.bat" -exec bash -c 'for f; do new="${f%.bat}.sh"; sed -e "s/echo/echo/g" -e "s/set /export /g" -e "s/cd /cd /g" -e "s/md/mkdir/g" -e "s/rmdir/rmdir/g" -e "s/timeout /sleep /g" -e "s/::/#/g" -e "s/REM /# /g" < "$f" > "$new"; done' _ {} +
