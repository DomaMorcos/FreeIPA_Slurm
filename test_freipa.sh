echo "=========================================="
echo "   Simple FreeIPA User Test Script"
echo "=========================================="

echo
echo "1. Testing if users exist on compute nodes..."
echo "Command: getent passwd hpcuser1"
vagrant ssh compute1 -c "getent passwd hpcuser1"
vagrant ssh compute2 -c "getent passwd hpcuser1"

echo
echo "Command: getent passwd hpcuser2"
vagrant ssh compute1 -c "getent passwd hpcuser2"
vagrant ssh compute2 -c "getent passwd hpcuser2"

echo
echo "2. Testing valid authentication..."
echo "Command: echo 'TempPass123' | kinit hpcuser1"
vagrant ssh compute1 -c "echo 'TempPass123' | kinit hpcuser1 && echo 'SUCCESS: hpcuser1 authenticated on compute1' || echo 'FAILED: hpcuser1 auth failed on compute1'"

echo
echo "Command: echo 'TempPass123' | kinit hpcuser2"
vagrant ssh compute2 -c "echo 'TempPass123' | kinit hpcuser2 && echo 'SUCCESS: hpcuser2 authenticated on compute2' || echo 'FAILED: hpcuser2 auth failed on compute2'"

echo
echo "3. Testing INVALID authentication (should fail)..."
echo "Command: echo 'WrongPassword' | kinit hpcuser1"
vagrant ssh compute1 -c "echo 'WrongPassword' | kinit hpcuser1 && echo 'PROBLEM: Wrong password worked!' || echo 'GOOD: Wrong password rejected for hpcuser1'"

echo
echo "Command: echo 'BadPass123' | kinit hpcuser2"
vagrant ssh compute2 -c "echo 'BadPass123' | kinit hpcuser2 && echo 'PROBLEM: Wrong password worked!' || echo 'GOOD: Wrong password rejected for hpcuser2'"

echo
echo "Command: echo 'AnyPassword' | kinit nonexistentuser"
vagrant ssh compute1 -c "echo 'AnyPassword' | kinit nonexistentuser && echo 'PROBLEM: Fake user worked!' || echo 'GOOD: Fake user rejected'"

echo
echo "4. Testing user login..."
echo "Command: sudo su - hpcuser1 -c 'whoami'"
vagrant ssh compute1 -c "sudo su - hpcuser1 -c 'whoami'"
vagrant ssh compute1 -c "sudo su - hpcuser2 -c 'whoami'"
vagrant ssh compute2 -c "sudo su - hpcuser1 -c 'whoami'"
vagrant ssh compute2 -c "sudo su - hpcuser2 -c 'whoami'"

echo
echo "5. Testing group membership..."
echo "Command: getent group hpc-users"
vagrant ssh compute1 -c "getent group hpc-users"
vagrant ssh compute2 -c "getent group hpc-users"

echo
echo "=========================================="
echo "   Test Complete"
echo "=========================================="