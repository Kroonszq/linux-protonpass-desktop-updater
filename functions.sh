

function check_requirements() {

    # Check if proton-pass is installed
    if dpkg -l proton-pass > /dev/null; then
      echo "installed"
    else
      echo "Not installed"
    fi

    if dpkg -l proton-pass > /dev/null; then
      echo "installed"
    else
      echo "Not installed"
    fi
}


log(){
  case $1 in
    debug|info|trace|error|warning)
      logger -t "$FILE_NAME" -p "user.$1" "$2"
    ;;
    *)
      echo "Invalid log level: $1, log levels allowed: debug, info, trace, error & warning"
    ;;
  esac
}