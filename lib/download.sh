

download_versions(){
    local output_file=$1
    
    curl -s  https://proton.me/download/PassDesktop/linux/x64/version.json > $output_file
}