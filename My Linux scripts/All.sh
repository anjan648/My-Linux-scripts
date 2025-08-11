#!/bin/bash

# -------------------------
# List of users
# -------------------------
users=(
a_201053023
a_201032855
a_201052841
a_201040186
)

# -------------------------
# 1. Update account and password expiry
# -------------------------
EXPIRY_DATE="2025-08-05"

echo "========== EXTENDING ACCOUNT AND PASSWORD EXPIRY =========="
for username in "${users[@]}"; do
    echo "Processing user: $username"

    if id "$username" &>/dev/null; then
        chage -E "$EXPIRY_DATE" "$username"
        chage -M 90 "$username"
        echo "  ✅ Expiry updated for $username (Account: $EXPIRY_DATE, Password max age: 90 days)"
    else
        echo "  ❌ User $username does not exist. Skipping."
    fi
    echo ""
done

# -------------------------
# 2. Check password expiry info
# -------------------------
echo "========== PASSWORD EXPIRY INFO =========="
for user in "${users[@]}"; do
  echo "===== $user ====="
  chage -l "$user"
  echo
done



# -------------------------
# 3. Check sudo access
# -------------------------
echo "========== CHECKING SUDO ACCESS =========="

for user in "${users[@]}"; do
  echo "===== $user ====="
  
  sudoers_match=$(grep -w "$user" /etc/sudoers 2>/dev/null)
  sudoersd_matches=$(grep -rwn "$user" /etc/sudoers.d/ 2>/dev/null)

  if [[ -n "$sudoers_match" || -n "$sudoersd_matches" ]]; then
    echo "✅ Sudo access FOUND for $user"

    if [[ -n "$sudoers_match" ]]; then
      echo "--- Entry from /etc/sudoers ---"
      echo "$sudoers_match"
    fi

    if [[ -n "$sudoersd_matches" ]]; then
      echo "--- Entries from /etc/sudoers.d/ ---"
      echo "$sudoersd_matches"
    fi
  else
    echo "❌ No sudo access entry found for $user"
  fi

  echo ""
done
