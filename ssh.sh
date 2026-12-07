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
# ecdh-sha2-nistp256 first; prepend the hybrid post-quantum ones. ssh refuses
# to load a config naming an algorithm it doesn't know (OpenSSH < 9.9).
pq_kex="mlkem768x25519-sha256,sntrup761x25519-sha512"
kex_line=""
if [ "$(ssh -Q kex | grep -cxE "${pq_kex//,/|}")" -eq 2 ]; then
	kex_line="  KexAlgorithms ^$pq_kex"
else
	echo "  this ssh lacks $pq_kex; skipping KexAlgorithms"
fi

# The Host * before Include resets the scope; otherwise the synced config
# would only be read for github.com.
cat >"$ssh_config" <<EOC
Host *
  StrictHostKeyChecking accept-new
$kex_line

Host github.com
  SecurityKeyProvider $sk_provider
  IdentityFile ~/.ssh/id_github

Host *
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

# Append, so keys of other machines already trusted for verification stay.
signer="$(git config --global user.email) namespaces=\"git\" $(cut -d' ' -f1,2 "$key.pub")"
touch "$ssh_dir/allowed_signers"
grep -qxF "$signer" "$ssh_dir/allowed_signers" || printf '%s\n' "$signer" >>"$ssh_dir/allowed_signers"
