

installed_version_number() {
    dpkg-query -W -f='${Version}\n' proton-pass 2>/dev/null
}


extract_latest_stable_release() {
    local json_file=$1
    jq '.Releases' $json_file | jq -r 'map(select(.CategoryName | . == "Stable")) | sort_by(.Version) | reverse | [first]'
}

extract_version_number(){
    echo $1 | jq '.[0].Version' | tr -d ".\""
}

extract_distro_specific_download(){
    local json=$1
    local distro_identifier=$2

    echo $json | jq -r --arg id "$distro_identifier"  '.[0].File | map(select('.Identifier' | . == $id))'
}



extract_sha512_check_sum(){

}

extract_download_url(){

}