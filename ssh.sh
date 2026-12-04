# setup .ssh/config and a Secure Enclave key for GitHub (auth + commit signing)
echo "Installing ssh config"

ssh_dir="$HOME/.ssh"
ssh_config="$ssh_dir/config"
key="$ssh_dir/id_github"
sk_provider=/usr/lib/ssh-keychain.dylib

mkdir -p "$ssh_dir"
chmod 700 "$ssh_dir"

# Entries here come before the Include, so they win over the synced config.
# KexAlgorithms: macOS /etc/ssh/crypto.conf puts non-post-quantum
# ecdh-sha2-nistp256 first; prepend the hybrid post-quantum ones.
cat >"$ssh_config" <<EOC
Host *
  StrictHostKeyChecking accept-new
  KexAlgorithms ^mlkem768x25519-sha256,sntrup761x25519-sha512

Host github.com
  SecurityKeyProvider $sk_provider
  IdentityFile ~/.ssh/id_github

Include ~/Dropbox/sync/ssh/conf/*
EOC
chmod 600 "$ssh_config"

if [ ! -f "$key" ]; then
	echo "  creating a non-exportable Secure Enclave key"
	label="github-ssh"
	sc_auth create-ctk-identity -l "$label" -k p-256-ne -t none -N "$label"

	tmp="$(mktemp -d)"
	askpass="$tmp/askpass"
	printf '#!/bin/sh\necho ""\n' >"$askpass"
	chmod 700 "$askpass"
	# Writes a key handle, not key material; the PIN prompt is unused for Secure Enclave keys.
	(cd "$tmp" && SSH_ASKPASS="$askpass" SSH_ASKPASS_REQUIRE=force \
		ssh-keygen -w "$sk_provider" -K -N "" </dev/null)
	mv "$tmp"/id_ecdsa_sk_rk_"$label" "$key"
	sed "s/ ssh:\$/ $(scutil --get LocalHostName)-secure-enclave/" \
		"$tmp"/id_ecdsa_sk_rk_"$label".pub >"$key.pub"
	rm -rf "$tmp"
	chmod 600 "$key"

	echo "  register it on GitHub for both authentication and signing:"
	echo "    gh ssh-key add $key.pub --type authentication --title \"\$(scutil --get LocalHostName) (Secure Enclave)\""
	echo "    gh ssh-key add $key.pub --type signing --title \"\$(scutil --get LocalHostName) (Secure Enclave)\""
fi

link_file "$start_dir/bin/ssh-sk-keygen" "$HOME/.local/bin/ssh-sk-keygen"

printf '%s namespaces="git" %s\n' "$(git config --global user.email)" "$(cut -d' ' -f1,2 "$key.pub")" \
	>"$ssh_dir/allowed_signers"
