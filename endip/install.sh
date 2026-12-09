#!/bin/bash

#colors
red='\033[0;31m'
green='\033[0;32m'
yellow='\033[0;33m'
blue='\033[0;34m'
purple='\033[0;35m'
cyan='\033[0;36m'
rest='\033[0m'

# Bilingual UI: English (default) and Persian. Set WARP_LANG=fa to skip the prompt.
UI_LANG="${WARP_LANG:-}"
if [ -z "$UI_LANG" ]; then
	printf '%b\n' "${cyan}Select language / زبان را انتخاب کنید:${rest}"
	printf '%b\n' "${cyan}[1] English${rest}"
	printf '%b\n' "${cyan}[2] فارسی${rest}"
	printf '%b' "${cyan}Choice [1]: ${rest}"
	read -r lang_choice || lang_choice=1
	case "$lang_choice" in
		2|fa|FA|Fa) UI_LANG=fa ;;
		*) UI_LANG=en ;;
	esac
fi

# T "English text" "Persian text" -> prints the active language
T() {
	if [ "$UI_LANG" = "fa" ]; then
		printf '%s' "$2"
	else
		printf '%s' "$1"
	fi
}

case "$(uname -m)" in
x86_64 | x64 | amd64)
	cpu=amd64
	;;
i386 | i686)
	cpu=386
	;;
armv8 | armv8l | arm64 | aarch64)
	cpu=arm64
	;;
armv7l)
	cpu=arm
	;;
*)
	echo "$(T "The current architecture is $(uname -m), not supported" "معماری $(uname -m) پشتیبانی نمی‌شود")"
	exit
	;;
esac

cfwarpIP() {
	if [[ ! -f "$PREFIX/bin/warpendpoint" ]]; then
		echo "$(T "Downloading warpendpoint program" "در حال دریافت برنامه warpendpoint")"
		if [[ -n $cpu ]]; then
			curl -L -o warpendpoint -# --retry 2 https://raw.githubusercontent.com/Ptechgithub/warp/main/endip/$cpu
			cp warpendpoint $PREFIX/bin
			chmod +x $PREFIX/bin/warpendpoint
		fi
	fi
}

# IPv4 /24 ranges used for scanning (each range = 256 IPs)
ipv4_prefixes=(
	162.159.192 162.159.193 162.159.195
	188.114.96 188.114.97 188.114.98 188.114.99
	8.34.146 8.39.214 8.39.204 8.6.112 8.35.211 8.39.125 8.47.69
)
ipv4_max=$((${#ipv4_prefixes[@]} * 256))

# Ask for a positive whole number. Usage: read_positive_int "prompt" variable_name
read_positive_int() {
	local value
	while true; do
		echo -en "$1"
		read -r value || exit 1
		if [[ "$value" =~ ^[0-9]{1,6}$ ]] && [ "$((10#$value))" -gt 0 ]; then
			printf -v "$2" '%s' "$((10#$value))"
			return
		fi
		echo -e "${red}$(T "Invalid input. Please enter a whole number greater than 0 (max 999999)." "ورودی نامعتبر است. لطفاً عددی صحیح بزرگتر از ۰ وارد کنید (حداکثر ۹۹۹۹۹۹).")${rest}"
	done
}

# Ask how many healthy endpoints are needed and how many IPs may be tested
# Usage: scan_params v4|v6
scan_params() {
	local hint=""
	if [ "$1" = "v4" ]; then
		hint="$(T " (max $ipv4_max)" " (حداکثر $ipv4_max)")"
	fi
	echo -e "${cyan}$(T "How many healthy endpoints do you need, and how many IPs should be tested?" "به چند endpoint سالم نیاز دارید و چند IP باید تست شوند؟")${rest}"
	read_positive_int "${yellow}$(T "Endpoints required: " "تعداد endpoint‌های موردنیاز: ")${rest}" endpoints_needed
	read_positive_int "${yellow}$(T "IPs to test" "IP‌های قابل تست")${hint}: ${rest}" iplist
}

endipv4() {
	local prefixes=("${ipv4_prefixes[@]}")
	local max=$ipv4_max
	local -A seen=()
	local n=0 tries=0 ip
	temp=()
	if [ "$iplist" -gt "$max" ]; then
		echo -e "${yellow}$(T "Only $max unique IPv4 addresses are available in the scan ranges. IPs to test set to $max." "تنها $max آدرس IPv4 یکتا در محدوده اسکن موجود است. تعداد IP‌های تست به $max تنظیم شد.")${rest}"
		iplist=$max
	fi
	while [ "$n" -lt "$iplist" ]; do
		ip="${prefixes[$((tries % ${#prefixes[@]}))]}.$((RANDOM % 256))"
		tries=$((tries + 1))
		if [ -z "${seen[$ip]}" ]; then
			seen[$ip]=1
			temp[$n]=$ip
			n=$((n + 1))
		fi
	done
}

endipv6() {
	local prefixes=(d0 d1)
	local -A seen=()
	local n=0 tries=0 ip
	temp=()
	while [ "$n" -lt "$iplist" ]; do
		printf -v ip '[2606:4700:%s::%x:%x:%x:%x]' "${prefixes[$((tries % ${#prefixes[@]}))]}" \
			$((RANDOM * 2 + RANDOM % 2)) $((RANDOM * 2 + RANDOM % 2)) \
			$((RANDOM * 2 + RANDOM % 2)) $((RANDOM * 2 + RANDOM % 2))
		tries=$((tries + 1))
		if [ -z "${seen[$ip]}" ]; then
			seen[$ip]=1
			temp[$n]=$ip
			n=$((n + 1))
		fi
	done
}

# Wgcf
generate() {
	if ! command -v wgcf &>/dev/null; then
		echo -e "${purple}*********************${rest}"
		echo -e "${green}$(T "Downloading the required file ..." "در حال دریافت فایل موردنیاز ...")${rest}"
		if [[ "$(uname -o)" == "Android" ]]; then
			if ! command -v curl &>/dev/null; then
				pkg install curl -y
			fi
			if [[ -n $cpu ]]; then
				curl -o "$PREFIX/bin/wgcf" -L "https://raw.githubusercontent.com/Ptechgithub/warp/main/endip/wgcf"
				chmod +x "$PREFIX/bin/wgcf"
			fi
		else
			curl -L -o wgcf -# --retry 2 "https://github.com/ViRb3/wgcf/releases/download/v2.2.24/wgcf_2.2.24_linux_$cpu"
			cp wgcf "$PREFIX/usr/local/bin"
			chmod +x "$PREFIX/usr/local/bin/wgcf"
		fi
	fi
	echo -e "${purple}*********************${rest}"
	echo -e "${green}$(T "Generating free warp config . please wait ..." "در حال ساخت کانفیگ رایگان WARP، لطفاً صبر کنید ...")${rest}"
	echo ""
	rm wgcf-account.toml >/dev/null 2>&1
	wgcf register --accept-tos
	echo -e "${blue}***********************${rest}"
	wgcf generate

	if [ -f wgcf-profile.conf ]; then
		show
	else
		echo -e "${red}$(T "wgcf-profile.conf not found in current path or failed to install" "فایل wgcf-profile.conf در مسیر جاری یافت نشد یا نصب آن ناموفق بود")${rest}"
	fi
}

v2ray() {
	urlencode() {
		local string="$1"
		local length="${#string}"
		local urlencoded=""
		for ((i = 0; i < length; i++)); do
			local c="${string:$i:1}"
			case $c in
			[a-zA-Z0-9.~_-]) urlencoded+="$c" ;;
			*)
				printf -v hex "%02X" "'$c"
				urlencoded+="%${hex: -2}"
				;;
			esac
		done
		echo "$urlencoded"
	}

	PrivateKey=$(awk -F' = ' '/PrivateKey/{print $2}' wgcf-profile.conf)
	Address=$(awk -F' = ' '/Address/{print $2}' wgcf-profile.conf | tr '\n' ',' | sed 's/,$//;s/,/, /g')
	PublicKey=$(awk -F' = ' '/PublicKey/{print $2}' wgcf-profile.conf)
	MTU=$(awk -F' = ' '/MTU/{print $2}' wgcf-profile.conf)

	WireguardURL="wireguard://$(urlencode "$PrivateKey")@$Endip_v46?address=$(urlencode "$Address")&publickey=$(urlencode "$PublicKey")&mtu=$(urlencode "$MTU")#Peyman_WireGuard"

	echo $WireguardURL
}

show() {
	echo ""
	sleep1
	clear
	if [ -s result.csv ]; then
		Endip_v46=$(awk 'NR==2 {split($1, arr, ","); print arr[1]}' result.csv)
		sed -i "s/Endpoint =.*/Endpoint = $Endip_v46/g" wgcf-profile.conf
	else
		Endip_v46="engage.cloudflareclient.com:2408"
	fi
	echo -e "${purple}************************************${rest}"
	echo -e "${purple}*   👇${green}$(T "Here is WireGuard Config" "این کانفیگ WireGuard است")👇   ${purple}*${rest}"
	echo -e "${purple}************************************${rest}"
	echo -e "${cyan}       👇$(T "Copy for :" "کپی برای :")${yellow}[Nekobox] 👇${rest}"
	echo ""
	echo -e "${green}$(cat wgcf-profile.conf)${rest}"
	echo ""
	echo -e "${purple}************************************${rest}"
	echo -e "${cyan}       👇$(T "Copy for :" "کپی برای :")${yellow}[V2rayNG] 👇${rest}"
	echo ""
	echo -e "${green}$(v2ray)${rest}"
	echo ""
	echo -e "${purple}************************************${rest}"
	echo -e "${yellow}1) ${blue}$(T "if you couldn't paste it in " "اگر نتوانستید آن را در ")${yellow}V2rayNG${blue}$(T " or " " یا ")${yellow}Nekobox${blue}$(T ", copy it to a text editor and remove any extra spaces." "، آن را در یک ویرایشگر متن کپی کرده و فاصله‌های اضافی را حذف کنید.")${rest}"
	echo ""
	echo -e "${yellow}2) ${blue}$(T "If you're using " "اگر از ")${yellow}IPv6 ${blue}$(T "in " "در ")${yellow}V2rayNG, ${blue}$(T "place IPV6 inside" "آدرس IPv6 را داخل")${yellow} [ ] ${blue}$(T "example: " "مثال: ")${yellow}[2606:4700:d0::1836:b925:ebb2:5eb1] ${rest}"
	echo -e "${purple}************************************${rest}"
}

endipresult() {
	local batch_size=50 offset=0 tested=0 found=0 size
	local scanner="./warpendpoint"
	ulimit -n 102400
	chmod +x warpendpoint >/dev/null 2>&1
	if command -v warpendpoint &>/dev/null; then
		scanner="warpendpoint"
	fi

	# Scan in small batches and stop as soon as enough healthy endpoints are found
	: >healthy.tmp
	while [ "$tested" -lt "$iplist" ] && [ "$found" -lt "$endpoints_needed" ]; do
		size=$((iplist - offset))
		[ "$size" -gt "$batch_size" ] && size=$batch_size
		printf '%s\n' "${temp[@]:offset:size}" | sort -u >ip.txt
		rm -f batch.csv
		echo -e "${cyan}$(T "Testing IPs " "در حال تست IP‌های ")$((offset + 1))-$((offset + size))$(T " of " " از ")$iplist ...${rest}"
		"$scanner" -file ip.txt -output batch.csv
		offset=$((offset + size))
		tested=$offset
		if [ -f batch.csv ]; then
			awk -F, '$1!="IP:PORT" && $3!="timeout ms" {print}' batch.csv >>healthy.tmp
		fi
		found=$(sort -u healthy.tmp | wc -l)
		echo -e "${green}$(T "Healthy endpoints so far: " "endpoint‌های سالم تاکنون: ")$found / $endpoints_needed${rest}"
	done

	# Build result.csv (header + healthy endpoints, best first)
	{
		echo "IP:PORT, LOSS, DELAY"
		sort -u healthy.tmp | sort -t, -nk2 -nk3
	} >result.csv

	clear
loss_label=$(T "Packet Loss Rate " "نرخ ازدستدادن بسته ")
delay_label=$(T "Average Delay " "میانگین تأخیر ")
cat result.csv | head -n $((endpoints_needed + 1)) | awk -F, -v loss="$loss_label" -v delay="$delay_label" '{print "Endpoint "$1" "loss" "$2" "delay" "$3}'
	Endip_v4=$(cat result.csv | grep -oE "[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+:[0-9]+" | head -n 1)
	Endip_v6=$(cat result.csv | grep -oE "\[.*\]:[0-9]+" | head -n 1)
	delay=$(cat result.csv | grep -oE "[0-9]+ ms|timeout" | head -n 1)
	echo ""
	if [ "$found" -ge "$endpoints_needed" ]; then
		echo -e "${green}$(T "Found $found healthy endpoint(s) (required: $endpoints_needed) after testing $tested IP(s)." "$found endpoint‌های سالم یافت شد (موردنیاز: $endpoints_needed) پس از تست $tested IP.")${rest}"
	else
		echo -e "${yellow}$(T "Only $found healthy endpoint(s) found out of $endpoints_needed required, after testing all $tested IP(s)." "تنها $found endpoint‌های سالم از $endpoints_needed موردنیاز یافت شد، پس از تست همه $tested IP.")${rest}"
	fi
	echo -e "${green}$(T "Results Saved in result.csv" "نتایج در result.csv ذخیره شد")${rest}"
	echo ""
	if [ "$Endip_v4" ]; then
		echo -e "${purple}************************************${rest}"
		echo -e "${purple}*           ${yellow}$(T "Best IPv4:Port" "بهترین IPv4:Port")${purple}         *${rest}"
		echo -e "${purple}*                                  *${rest}"
		echo -e "${purple}*          ${cyan}$Endip_v4${purple}     *${rest}"
		echo -e "${purple}*           ${cyan}$(T "Delay: " "تأخیر: ")${green}[$delay]        ${purple}*${rest}"
		echo -e "${purple}************************************${rest}"
	elif [ "$Endip_v6" ]; then
		echo -e "${purple}********************************************${rest}"
		echo -e "${purple}*          ${yellow}$(T "Best [IPv6]:Port" "بهترین [IPv6]:Port")                ${purple}*${rest}"
		echo -e "${purple}*                                          *${rest}"
		echo -e "${purple}* ${cyan}$Endip_v6${purple} *${rest}"
		echo -e "${purple}*           ${cyan}$(T "Delay: " "تأخیر: ")${green}[$delay]               ${purple}*${rest}"
		echo -e "${purple}********************************************${rest}"
	else
		echo -e "${red}$(T " No valid IP addresses found." " هیچ آدرس IP معتبری یافت نشد.")${rest}"
	fi
	rm warpendpoint >/dev/null 2>&1
	rm -rf ip.txt batch.csv healthy.tmp
	exit
}

# Run wire-g and get Wireguard Config
wire-g() {
	if [ ! -f "$PREFIX/bin/wire-g" ]; then
		if [ -f "$HOME/.termux" ]; then
			if ! command -v wg &>/dev/null || ! command -v jq &>/dev/null || ! command -v xz &>/dev/null || ! command -v bzip2 &>/dev/null; then
				pkg update -y && pkg upgrade -y
				pkg install wireguard-tools jq xz-utils bzip2 -y
			fi
		else
			if ! command -v wg &>/dev/null || ! command -v jq &>/dev/null || ! command -v xz &>/dev/null || ! command -v bzip2 &>/dev/null; then
				apt update -y
				apt install wireguard-tools jq xz-utils bzip2 -y
			fi
		fi
		curl -o $PREFIX/bin/wire-g https://raw.githubusercontent.com/Ptechgithub/warp/main/wire-g.sh
		chmod +x $PREFIX/bin/wire-g
		echo ""
		echo -e "${purple}*********************${rest}"
		echo -e "${yellow}$(T "Run --> " "اجرا --> ")${green}wire-g${rest}"
		echo -e "${yellow}$(T "Help --> " "راهنما --> ")${green}wire-g -h${rest}"
		echo -e "${purple}*********************${rest}"
	else
		echo ""
		echo -e "${purple}*********************${rest}"
		echo -e "${yellow}$(T "Run --> " "اجرا --> ")${green}wire-g${rest}"
		echo -e "${yellow}$(T "Help --> " "راهنما --> ")${green}wire-g -h${rest}"
		echo -e "${purple}*********************${rest}"
	fi
}

# License cloner
cloner() {
	if ! command -v wg &>/dev/null; then
		if [ -d "$PREFIX" ] && [ "$(uname -o)" = "Android" ]; then
			echo "$(T "Installing wireguard-tools" "در حال نصب wireguard-tools")"
			pkg install wireguard-tools -y
			pkg install jq -y
		elif [ -x "$(command -v apt)" ]; then
			echo "$(T "Installing wireguard-tools on Debian/Ubuntu" "در حال نصب wireguard-tools روی Debian/Ubuntu")"
			sudo apt update -y && sudo apt install wireguard-tools -y
		elif [ -x "$(command -v yum)" ]; then
			echo "$(T "Installing wireguard-tools on CentOS/RHEL" "در حال نصب wireguard-tools روی CentOS/RHEL")"
			sudo yum install epel-release -y && sudo yum install kmod-wireguard wireguard-tools -y
		elif [ -x "$(command -v dnf)" ]; then
			echo "$(T "Installing wireguard-tools on Fedora" "در حال نصب wireguard-tools روی Fedora")"
			sudo dnf install wireguard-tools -y
		elif [ -x "$(command -v zypper)" ]; then
			echo "$(T "Installing wireguard-tools on openSUSE" "در حال نصب wireguard-tools روی openSUSE")"
			sudo zypper install wireguard-tools -y
		fi
	fi

	licenses=(
		"0L156IFo-Xlou7509-cL0kj975"
		"1E987bRY-KI8167Rp-2cO3I5a0"
		"450sxY1P-0927yEPv-538cGDa0"
		"82gHq31I-785W3PSO-1rW35X9v"
		"BQ91v37L-s296aVH3-5p34vXS6"
		"8NP103zQ-u2T68YS3-b3Cy25H9"
		"6M10oEq7-HA0h5y92-F42KMv61"
		"Pi0n45K6-24ON7A1C-7Q18My2n"
		"q36pSa91-240vtF1s-F25r10gZ"
		"H9y510oc-PR53o01f-cW176f0y"
		"Y4v03C5u-Ad81i3z5-PQ30z45f"
		"8V2hX14D-D0SR78w3-2ule45m3"
		"7V9p34gb-9hlI5Y64-C35dO6l2"
		"MAa9251S-M19y53Hb-05cJ2hS4"
		"R7k0j3p4-5B14RK6p-C8F6vw72"
		"X16yb7g2-1P3fH56y-x8L7e1D0"
		"5hc0L42Z-f15su76j-r0N8ia43"
		"8wnc27d1-C5F3d2y9-45eKs3F9"
		"05skL7r1-d683ZSB0-7RrT964j"
		"iTP2I901-821KdD5h-2840MpQv"
		"14b68TNu-v801R2Mi-690t7vYu"
		"QPIE0458-1VDX92W5-70e2iNA3"
		"53RN8G7d-24J59kYR-08b4v9RU"
		"G438E2Ve-uH4sE653-Kn53fJ76"
		"21Ig0LE8-47emp59P-N190Vf5z"
	)

	echo -e "${cyan}######################${rest}"
	echo -en "${green}$(T "Enter a license " "لایسنس را وارد کنید ")(${yellow}$(T "Press Enter to use a random license, may not work" "برای استفاده از لایسنس تصادفی، کلید Enter را فشار دهید؛ ممکن است کار نکند")${green}): ${rest}"
	read -r input_license

	if [ -z "$input_license" ]; then
		# Choose a random license from the list
		license=$(shuf -n 1 -e "${licenses[@]}")
	else
		license="$input_license"
	fi
	echo -e "${cyan}######################${rest}"
	echo -e "${purple} $(T "Warp License cloner" "کلونر لایسنس WARP") ${rest}"
	echo -e "${green}$(T "Starting..." "در حال شروع ...")${rest}"
	echo -e "${purple}-------------------------------------${rest}"
	while true; do
		# Requirements
		if [ $(type -p wg) ]; then
			private_key=$(wg genkey)
			public_key=$(wg pubkey <<<"$private_key")
		else
			wg_api=$(curl -m5 -sSL https://wg-key.forvps.gq/)
			private_key=$(awk 'NR==2 {print $2}' <<<"$wg_api")
			public_key=$(awk 'NR==1 {print $2}' <<<"$wg_api")
		fi
		install_id=$(tr -dc 'A-Za-z0-9' </dev/urandom | head -c 22)
		fcm_token="${install_id}:APA91b$(tr -dc 'A-Za-z0-9' </dev/urandom | head -c 134)"
		rand=$(tr -dc '0-9' </dev/urandom | head -c 3)

		# Register
		response=$(curl --request POST "https://api.cloudflareclient.com/v0a${rand}/reg" \
			--silent \
			--location \
			--tlsv1.3 \
			--header 'User-Agent: okhttp/3.12.1' \
			--header "CF-Client-Version: a-6.33-${rand}" \
			--header 'Content-Type: application/json' \
			--data '{
	            "key": "'"${public_key}"'",
	            "install_id": "'"${install_id}"'",
	            "fcm_token": "'"${fcm_token}"'",
	            "tos": "'"$(date +"%Y-%m-%dT%H:%M:%S.000Z")"'",
	            "model": "PC",
	            "serial_number": "'"${install_id}"'",
	            "locale": "en_US"
	        }')

		echo "$response" | jq . >warp-config.json

		# ___________________________________________
		# Change License
		id=$(jq -r '.id' <warp-config.json)
		token=$(jq -r '.token' <warp-config.json)
		license="${license}"

		response=$(curl --request PUT "https://api.cloudflareclient.com/v0a${rand}/reg/${id}/account" \
			--silent \
			--location \
			--header 'User-Agent: okhttp/3.12.1' \
			--header "CF-Client-Version: a-6.33-${rand}" \
			--header 'Content-Type: application/json' \
			--header "Authorization: Bearer ${token}" \
			--data '{
	            "license": "'"$license"'"
	        }')

		# ___________________________________________
		# Patch Account
		patch_one_response=$(curl -X PATCH "https://api.cloudflareclient.com/v0a${rand}/reg/${id}/account" \
			--silent \
			--location \
			--header 'User-Agent: okhttp/3.12.1' \
			--header "CF-Client-Version: a-6.33-${rand}" \
			--header 'Content-Type: application/json' \
			--header "Authorization: Bearer ${token}" \
			--data '{"active": true}')

		# ___________________________________________
		# Get Data
		get_response=$(curl -X GET "https://api.cloudflareclient.com/v0a${rand}/reg/${id}" \
			--silent \
			--header "Authorization: Bearer ${token}" \
			--header "Accept: application/json" \
			--header "Accept-Encoding: gzip" \
			--header "Cf-Client-Version: a-6.3-${rand}" \
			--header "User-Agent: okhttp/3.12.1" \
			--output - | gunzip -c | jq .)

		id=$(echo "$get_response" | jq -r '.id')
		balance=$(echo "$get_response" | jq -r '.account.quota')
		quota=$((balance / 1000000000))
		# ___________________________________________
		# Change License Again
		license=$(jq -r '.account.license' <warp-config.json)

		response=$(curl --request PUT "https://api.cloudflareclient.com/v0a${rand}/reg/${id}/account" \
			--silent \
			--location \
			--header 'User-Agent: okhttp/3.12.1' \
			--header "CF-Client-Version: a-6.33-${rand}" \
			--header 'Content-Type: application/json' \
			--header "Authorization: Bearer ${token}" \
			--data '{
	            "license": "'"$license"'"
	        }')

		# ___________________________________________
		# Patch Account Again
		patch_two_response=$(curl -X PATCH "https://api.cloudflareclient.com/v0a${rand}/reg/${id}/account" \
			--silent \
			--location \
			--header 'User-Agent: okhttp/3.12.1' \
			--header "CF-Client-Version: a-6.33-${rand}" \
			--header 'Content-Type: application/json' \
			--header "Authorization: Bearer ${token}" \
			--data '{"active": true}' | jq . >/dev/null 2>&1)

		if [ "$(echo "$patch_two_response" | jq '.result')" != "null" ]; then
			license=$(jq -r '.account.license' <warp-config.json)
			echo -e "${green}$license ${rest}| ${cyan}$quota${rest}"
			echo -e "${purple}-------------------------------------${rest}"
			echo "$license | $quota" >>output.txt
		fi

		# ___________________________________________
		# Delete Account
		response=$(curl -s -o /dev/null -w "%{http_code}" -X DELETE "https://api.cloudflareclient.com/v0a${rand}/reg/${id}" \
			--header "Authorization: Bearer ${token}" \
			--header "Accept: application/json" \
			--header "Accept-Encoding: gzip" \
			--header "Cf-Client-Version: a-6.3-${rand}" \
			--header "User-Agent: okhttp$license | $quota/3.12.1")

		if [ "$response" -ne 204 ]; then
			echo "$(T "Error: HTTP status code $response" "خطا: کد وضعیت HTTP برابر $response است")"
		fi
		rm warp-config.json >/dev/null 2>&1
		sleep 2
	done
}

#Menu
clear
echo -e "${cyan}$(T "By --> Peyman * Github.com/Ptechgithub * " "توسط --> Peyman * Github.com/Ptechgithub * ")${rest}"
echo -e "${cyan}$(T "Updated by --> soroushse7o * Github.com/soroushse7o * " "بهروزرسانی --> soroushse7o * Github.com/soroushse7o * ")${rest}"
echo ""
echo -e "${purple}**********************${rest}"
echo -e "${purple}*  ${green}$(T "Endpoint Scanner" "اسکنر Endpoint") ${purple} *${rest}"
echo -e "${purple}*  ${green}$(T "wire-g installer" "نصب‌کننده wire-g") ${purple} *${rest}"
echo -e "${purple}*  ${green}$(T "License cloner" "کلونر لایسنس")${purple}    *${rest}"
echo -e "${purple}**********************${rest}"
echo -e "${purple}[1] $(T "${cyan}Preferred${green} IPV4" "${cyan}IPv4${green} پیشنهادی")${purple}   * ${rest}"
echo -e "${purple}                     *${rest}"
echo -e "${purple}[2] $(T "${cyan}Preferred${green} IPV6" "${cyan}IPv6${green} پیشنهادی")${purple}   * ${rest}"
echo -e "${purple}                     *${rest}"
echo -e "${purple}[3] ${cyan}$(T "Free Config " "کانفیگ رایگان ")${green}Wgcf${purple} *${rest}"
echo -e "${purple}                     *${rest}"
echo -e "${purple}[4] ${cyan}$(T "Install " "نصب ")${green}wire-g${purple}   *${rest}"
echo -e "${purple}                     *${rest}"
echo -e "${purple}[5] ${cyan}$(T "License Cloner" "کلونر لایسنس")${purple}   *${rest}"
echo -e "${purple}                     *${rest}"
echo -e "${purple}[${red}0${purple}] $(T "Exit" "خروج")             *${rest}"
echo -e "${purple}**********************${rest}"
echo -en "${cyan}$(T "Enter your choice: " "انتخاب خود را وارد کنید: ")${rest}"
read -r choice
case "$choice" in
1)
	echo -e "${purple}*********************${rest}"
	cfwarpIP
	scan_params v4
	endipv4
	endipresult
	Endip_v4
	;;
2)
	echo -e "${purple}*********************${rest}"
	cfwarpIP
	scan_params v6
	endipv6
	endipresult
	Endip_v6
	;;
3)
	generate
	;;
4)
	wire-g
	;;
5)
	cloner
	;;
0)
	echo -e "${purple}*********************${rest}"
	echo -e "${cyan}$(T "By " "توسط ")${rest}"
	exit
	;;
*)
	echo -e "${yellow}********************${rest}"
	echo "$(T "Invalid choice. Please select a valid option." "انتخاب نامعتبر است. لطفاً گزینه‌های معتبر را انتخاب کنید.")"
	;;
esac
