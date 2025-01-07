# !pip install pycryptodome
# !pip install galois


from Crypto.Cipher import AES
import galois

def galois_multiply(a, b):
    GF = galois.GF(2**128, irreducible_poly=galois.Poly.Int(0x100000000000000000000000000000087))

    # Convert integers to field elements
    a_gf = GF(int(f'{a:0128b}'[::-1], 2))
    b_gf = GF(int(f'{b:0128b}'[::-1], 2))

    result = a_gf * b_gf

    return int(f'{result:0128b}'[::-1], 2)

def aes_encrypt_128bit(key, plaintext):
    cipher = AES.new(key, AES.MODE_ECB)
    return cipher.encrypt(plaintext)

def main():
    # Step 1:
    key = bytes.fromhex('feffe9928665731c6d6a8f9467308308')
    plaintext = bytes(16)

    encrypted = aes_encrypt_128bit(key, plaintext)
    hash_value = int.from_bytes(encrypted, byteorder='big')  # Convert to integer
    print(f"Step 1: H: {hex(hash_value)}")

    # Step 2:
    iv = int(input("Enter IV (128-bit integer in hex): "), 16)
    auth_data = galois_multiply(hash_value, iv)
    print(f"Step 2: IV: {hex(auth_data)}")
    iv+=1
    print(f"Y0: {hex(iv)}")
    temp = aes_encrypt_128bit(key, iv.to_bytes(16, byteorder='big'))
    temp_int = int.from_bytes(temp, byteorder='big')  # Convert bytes to integer for printing
    print(f"E(K, Y0): {hex(temp_int)}")



    # Step 3:
    header_length = int(input("Enter headerLength (128-bit integer in hex): "), 16)
    auth_data ^= header_length
    print(f"Step 3: auth_data after XOR with headerLength: {hex(auth_data)}")
    auth_data = galois_multiply(auth_data, hash_value)
    print(f"Step 3: auth_data: {hex(auth_data)}")

    # Step 4:
    payload_length = int(input("Enter payload_length (128-bit integer in hex): "), 16)
    auth_data ^= payload_length
    print(f"Step 4: auth_data after XOR with payload_length: {hex(auth_data)}")
    auth_data = galois_multiply(auth_data, hash_value)
    print(f"Step 4: auth_data: {hex(auth_data)}")




    # Step 5:
    num_entries = header_length - 3
    #auth_data = 0;
    header_bit_count = 0

    for i in range(num_entries):
        entry_hex = input(f"Enter header entry {i + 1} (128-bit integer in hex): ")
        entry = int(entry_hex, 16)

        entry_bit_length = len(entry_hex) * 4
        header_bit_count += entry_bit_length

        if len(entry_hex) < 32:
            entry <<= (128 - entry_bit_length)

        # if i == 0:
        #     auth_data = galois_multiply(hash_value, entry)
        # else:
        auth_data ^= entry
        print(f"Step 5.{i + 1}: auth_data after XOR with entry {i + 1}: {hex(auth_data)}")
        auth_data = galois_multiply(auth_data, hash_value)
        print(f"Step 5.{i + 1}: X{i+1}: {hex(auth_data)}")

    # if num_entries == 0:
    #     print("---------------")
    #     auth_data = galois_multiply(hash_value, 0)

    print(f"Total header bits processed: {header_bit_count}")

    # Step 7:
    ciphertexts = []
    payload_bit_count = 0

    for i in range(payload_length):
        payload_hex = input(f"Enter payload {i + 1} (up to 128-bit integer in hex): ")
        payload = int(payload_hex, 16)

        payload_bit_length = len(payload_hex) * 4
        payload_bit_count += payload_bit_length

        if len(payload_hex) < 32:
            payload <<= (128 - payload_bit_length)

        iv += 1
        print(f"Y{i+1}: {hex(iv)}")
        iv_encrypted = aes_encrypt_128bit(key, iv.to_bytes(16, byteorder='big'))
        iv_encrypted = int.from_bytes(iv_encrypted, byteorder='big')
        print(f"Step 7.{i + 1}: E(K, Y{i+1}) : {hex(iv_encrypted)}")

        ciphertext = iv_encrypted ^ payload

        if len(payload_hex) < 32:
            ciphertext &= (1 << 128) - (1 << (128 - payload_bit_length))

        ciphertexts.append(ciphertext)
        print(f"Step 7.{i + 1}: ciphertext: {hex(ciphertext)}")

        # XOR ciphertext with auth_data and perform Galois multiplication
        auth_data ^= ciphertext
        print(f"Step 7.{i + 1}: auth_data after XOR with ciphertext: {hex(auth_data)}")
        auth_data = galois_multiply(auth_data, hash_value)
        print(f"Step 7.{i + 1}: X{header_length+i+1}: {hex(auth_data)}")

    print(f"Total payload bits processed: {payload_bit_count}")

    # Step 8:
    length = ((header_length * 0x80) << 64) | payload_length * 0x80
    print(f"Step 8: Length value: {hex(length)}")

    auth_data ^= length
    print(f"Step 8: auth_data after XOR with length: {hex(auth_data)}")
    auth_data = galois_multiply(auth_data, hash_value)
    print(f"Step 8: auth_data after Galois multiplication with length: {hex(auth_data)}")

    temp_int = int.from_bytes(temp, byteorder='big')
    auth_tag = auth_data ^ temp_int
    print(f"Step 8: Auth tag: {hex(auth_tag)}")

if __name__ == "__main__":
    main()

#-------------testCase3
# IV:
#                cafebabefacedbaddecaf88800000000
#  HeaderLength:
#                3
#  PayloadLength:
#                4
#  Headers:
#  Payloads:
#                d9313225f88406e5a55909c5aff5269a
#                86a7a9531534f7da2e4c303d8a318a72
#                1c3c0c95956809532fcf0e2449a6b525
#                b16aedf5aa0de657ba637b391aafd255

#-------------testCase4
# IV:
#                cafebabefacedbaddecaf88800000000
#  HeaderLength:
#                5
#  PayloadLength:
#                4
#  Headers:
#                feedfacedeadbeeffeedfacedeadbeef
#                abaddad2000000000000000000000000
#  Payloads:
#                d9313225f88406e5a55909c5aff5269a
#                86a7a9531534f7da2e4c303d8a318a72
#                1c3c0c95956809532fcf0e2449a6b525
#                b16aedf5aa0de657ba637b3900000000


#-------------testCase
# IV:
#                feedfacedeadbeeffeedface00000000
#  HeaderLength:
#                6
#  PayloadLength:
#                2
#  Headers:
#                123456789abcdef0123456789abcdef0
#                fedcba9876543210fedcba9876543210
#                fedcba9876543210fedcba9876543210
#  Payloads:
#                deadbeefdeadbeefdeadbeefdeadbeef
#                feedfacedeadbeeffeedfacedeadbeef
#
# Step 8: Auth tag: 0xe6d67bb38dd419036f861634c627f7cf
