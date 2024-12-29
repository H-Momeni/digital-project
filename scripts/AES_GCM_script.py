#!pip install pycryptodome
#!pip install galois


from Crypto.Cipher import AES
import galois

def galois_multiply(a, b):
    # Define GF(2^128) with the irreducible polynomial x^128 + x^7 + x^2 + x + 1
    GF = galois.GF(2**128, irreducible_poly=galois.Poly.Int(0x100000000000000000000000000000087))

    # Convert integers to field elements
    a_gf = GF(int(f'{a:0128b}'[::-1], 2))
    b_gf = GF(int(f'{b:0128b}'[::-1], 2))

    # Perform Galois multiplication
    result = a_gf * b_gf

    return int(f'{result:0128b}'[::-1], 2)

def aes_encrypt_128bit(key, plaintext):
    cipher = AES.new(key, AES.MODE_ECB)
    return cipher.encrypt(plaintext)

def main():
    # Step 1: Encrypt 128 bits of binary 0 with a 128-bit key using AES
    key = bytes.fromhex('feffe9928665731c6d6a8f9467308308')  # Example 128-bit key
    plaintext = bytes(16)  # 128 bits of binary 0

    encrypted = aes_encrypt_128bit(key, plaintext)
    hash_value = int.from_bytes(encrypted, byteorder='big')  # Convert to integer
    print(f"Step 1: Hash value (AES output): {hex(hash_value)}")

    # Step 2: Input IV and perform Galois multiplication
    iv = int(input("Enter IV (128-bit integer in hex): "), 16)
    temp = aes_encrypt_128bit(key, iv.to_bytes(16, byteorder='big'))
    temp_int = int.from_bytes(temp, byteorder='big')  # Convert bytes to integer for printing
    print(f"temp: {hex(temp_int)}")
    auth_data = galois_multiply(hash_value, iv)
    print(f"Step 2: auth_data after Galois multiplication with encrypted IV: {hex(auth_data)}")


    # Step 3: Input headerLength and XOR with auth_data, then multiply with hash
    header_length = int(input("Enter headerLength (128-bit integer in hex): "), 16)
    auth_data ^= header_length
    print(f"Step 3: auth_data after XOR with headerLength: {hex(auth_data)}")
    auth_data = galois_multiply(auth_data, hash_value)
    print(f"Step 3: auth_data after Galois multiplication with hash: {hex(auth_data)}")

    # Step 4: Input payload_length and XOR with auth_data, then multiply with hash
    payload_length = int(input("Enter payload_length (128-bit integer in hex): "), 16)
    auth_data ^= payload_length
    print(f"Step 4: auth_data after XOR with payload_length: {hex(auth_data)}")
    auth_data = galois_multiply(auth_data, hash_value)
    print(f"Step 4: auth_data after Galois multiplication with hash: {hex(auth_data)}")


    length = ((header_length * 0x80) << 64) | payload_length * 0x80
    print(f"Step 8: Length value: {hex(length)}")

    # Step 5: Process headerLength-3 entries
    num_entries = header_length - 3
    print(num_entries)
    for i in range(num_entries):
        entry = int(input(f"Enter header entry {i+1} (128-bit integer in hex): "), 16)
        auth_data ^= entry
        print(f"Step 5.{i+1}: auth_data after XOR with entry {i+1}: {hex(auth_data)}")
        auth_data = galois_multiply(auth_data, hash_value)
        print(f"Step 5.{i+1}: auth_data after Galois multiplication with hash: {hex(auth_data)}")

    # Step 6: Print the final auth_data value
    print("Final auth_data value:", hex(auth_data))

    # Step 7: Process payload packets
    ciphertexts = []
    for i in range(payload_length):
        payload = int(input(f"Enter payload {i+1} (128-bit integer in hex): "), 16)
        iv += 1  # Increment IV
        print(f"iv: {hex(iv)}")
        iv_encrypted = aes_encrypt_128bit(key, iv.to_bytes(16, byteorder='big'))
        ciphertext = int.from_bytes(iv_encrypted, byteorder='big') ^ payload
        ciphertexts.append(ciphertext)
        print(f"Step 7.{i+1}: ciphertext: {hex(ciphertext)}")

        auth_data ^= ciphertext
        print(f"Step 7.{i+1}: auth_data after XOR with ciphertext: {hex(auth_data)}")
        auth_data = galois_multiply(auth_data, hash_value)
        print(f"Step 7.{i+1}: auth_data after Galois multiplication: {hex(auth_data)}")

        

    # Step 8: Process final length and auth tag
    
    

    auth_data ^= length
    print(f"Step 8: auth_data after XOR with length: {hex(auth_data)}")
    auth_data = galois_multiply(auth_data, hash_value)
    print (f"iv: {iv}")
    print(f"Step 8: auth_data after Galois multiplication with length: {hex(auth_data)}")

    temp_int = int.from_bytes(temp, byteorder='big')
    auth_tag = auth_data ^ temp_int
    print(f"Step 8: Auth tag: {hex(auth_tag)}")


if __name__ == "__main__":
    main()



# key:
#               0xfeffe9928665731c6d6a8f9467308308
# IV:
#               0xfeedfacedeadbeeffeedface00000001
# HeaderLength:
#               0x6
# PayloadLength:
#               0x2
# Headers:
#               0x123456789abcdef0123456789abcdef0
#               0xfedcba9876543210fedcba9876543210
#               0xfedcba9876543210fedcba9876543210
# Payloads:
#               0xdeadbeefdeadbeefdeadbeefdeadbeef
#               0xfeedfacedeadbeeffeedfacedeadbeef

# Auth tag: 0x48a089855a3b831d2f274c3a37f215a8
