#!/bin/bash

# Assumption: SecurityConfig.java and JwtAuthenticationFilter.java must exist as part of the project from the get-go.

# ========================================== #
# 1. OBTAIN ATTACKER AND VICTIM TOKENS       #
# ========================================== #

# Get ATTACKER token (User ID: 1)
ATTACKER_TOKEN=$(curl -s -X POST http://localhost:8080/auth/token \
-H "Content-Type: application/json" \
-d '{
  "username":"user",
  "password":"user123"
}' | grep -o '"token":"[^"]*' | grep -o '[^"]*$')
echo "Captured ATTACKER_TOKEN (ID 1):"
echo "$ATTACKER_TOKEN"
echo "----------------------------------------"

# Get VICTIM token (User ID: 2)
VICTIM_TOKEN=$(curl -s -X POST http://localhost:8080/auth/token \
-H "Content-Type: application/json" \
-d '{
  "username":"victim",
  "password":"victim123"
}' | grep -o '"token":"[^"]*' | grep -o '[^"]*$')
echo "Captured VICTIM_TOKEN (ID 2):"
echo "$VICTIM_TOKEN"
echo "----------------------------------------"


# =============================================== #
# 2. BOLA VULNERABLE STATE (Before Refactoring)   #
# =============================================== #

echo "=== VULNERABLE STATE TESTS ==="

# Show victim's profile original state using victim's token
echo "Victim viewing their own profile (ID 2):"
curl -H "Authorization: Bearer $VICTIM_TOKEN" http://localhost:8080/api/users/2 | jq

# BOLA READ: Attacker views Victim's profile using ATTACKER_TOKEN
echo -e "\nBOLA READ: Attacker viewing Victim's profile (ID 2) using Attacker Token:"
curl -H "Authorization: Bearer $ATTACKER_TOKEN" http://localhost:8080/api/users/2 | jq

# BOLA WRITE: Attacker modifies Victim's profile data using ATTACKER_TOKEN
echo -e "\nBOLA WRITE: Attacker changing Victim's (ID 2) email/bio:"
curl -X PUT http://localhost:8080/api/users/2 \
-H "Authorization: Bearer $ATTACKER_TOKEN" \
-H "Content-Type: application/json" \
-d '{
  "email":"hacked_victim@test.com",
  "bio":"Defaced by Attacker"
}' | jq

# Confirm data was altered on Victim's account
echo -e "\nConfirming Victim profile (ID 2) was successfully modified via BOLA:"
curl -H "Authorization: Bearer $VICTIM_TOKEN" http://localhost:8080/api/users/2 | jq
echo "----------------------------------------"


# ========================================================= #
# MANUAL LAB INTERMISSION STEPS:                            #
# - Fetch authenticated identity inside UserController      #
# - Implement ownership validation check:                  #
#     if (!id.equals(currentUserId)) { throw error }       #
# ========================================================= #


# ============================================ #
# 3. BOLA MITIGATED STATE (After Refactoring)  #
# ============================================ #

echo "=== MITIGATED STATE TESTS ==="

# !!! Obtain new tokens as the key might change upon app restart
ATTACKER_TOKEN=$(curl -s -X POST http://localhost:8080/auth/token \
-H "Content-Type: application/json" \
-d '{
  "username":"user",
  "password":"user123"
}' | grep -o '"token":"[^"]*' | grep -o '[^"]*$')

VICTIM_TOKEN=$(curl -s -X POST http://localhost:8080/auth/token \
-H "Content-Type: application/json" \
-d '{
  "username":"victim",
  "password":"victim123"
}' | grep -o '"token":"[^"]*' | grep -o '[^"]*$')


# BOLA READ Fixed test - Attacker tries to read Victim's profile (ID 2)
echo "Mitigated READ: Attacker trying to view Victim profile (Should fail with 403 Forbidden):"
curl -i -H "Authorization: Bearer $ATTACKER_TOKEN" http://localhost:8080/api/users/2
echo -e "\n"

# BOLA WRITE Fixed test - Attacker tries to alter Victim's profile (ID 2)
echo "Mitigated WRITE: Attacker trying to modify Victim profile (Should fail with 403 Forbidden):"
curl -i -X PUT http://localhost:8080/api/users/2 \
-H "Authorization: Bearer $ATTACKER_TOKEN" \
-H "Content-Type: application/json" \
-d '{
  "email":"attacker_try_again@test.com",
  "bio":"Trying to hack again"
}'
echo -e "\n"

# Confirming Victim's profile remains unchanged by verifying with victim token
echo "Verifying Victim profile (ID 2) was NOT modified:"
curl -H "Authorization: Bearer $VICTIM_TOKEN" http://localhost:8080/api/users/2 | jq