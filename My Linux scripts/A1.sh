#!/bin/bash

# Usage: ./extend_user_expiry.sh user1 [user2 ... up to 5 users]

if [ "$#" -lt 1 ] || [ "$#" -gt 5 ]; then
  echo "Usage: $0 <username1> [username2 ... up to 5 users]"
  exit 1
fi

for USERNAME in "$@"; do
  echo "Processing user: $USERNAME"

  # Check if user exists
  if ! id "$USERNAME" &>/dev/null; then
    echo "  User $USERNAME does not exist. Skipping."
    continue
  fi

  # Get current expiries
  ACCOUNT_EXPIRY=$(chage -l "$USERNAME" | grep "Account expires" | cut -d: -f2- | xargs)
  PASSWORD_EXPIRY=$(chage -l "$USERNAME" | grep "Password expires" | cut -d: -f2- | xargs)

  # Set new account expiry (30 days ahead of current or today)
  if [[ "$ACCOUNT_EXPIRY" == "never" || "$ACCOUNT_EXPIRY" == "never expires" ]]; then
    NEW_ACCOUNT_EXPIRY=$(date -d "+30 days" +%F)
  else
    NEW_ACCOUNT_EXPIRY=$(date -d "$ACCOUNT_EXPIRY +30 days" +%F)
  fi
  chage -E "$NEW_ACCOUNT_EXPIRY" "$USERNAME"

  # Set new password expiry (30 days ahead of current or today)
  if [[ "$PASSWORD_EXPIRY" == "never" || "$PASSWORD_EXPIRY" == "never expires" ]]; then
    NEW_PASSWORD_EXPIRY=$(date -d "+30 days" +%F)
  else
    NEW_PASSWORD_EXPIRY=$(date -d "$PASSWORD_EXPIRY +30 days" +%F)
  fi
  chage -d "$(date -d "$NEW_PASSWORD_EXPIRY -30 days" +%F)" "$USERNAME"

  echo "  Account expiry extended to: $NEW_ACCOUNT_EXPIRY"
  echo "  Password expiry extended to: $NEW_PASSWORD_EXPIRY"
  echo "  Updated chage details for $USERNAME:"
  chage -l "$USERNAME"
  echo ""
done
