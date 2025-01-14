from Crypto.Cipher import AES

def aes_encrypt_128bit(key, plaintext):
    cipher = AES.new(key, AES.MODE_ECB)
    return cipher.encrypt(plaintext)

def main():
    # Step 1:
    key = bytes.fromhex('0e7e3c4741a4c0182124d68356688980')
    plaintext = int(input("Enter plaintext: "), 16)

    #print(f"Y0: {hex(plaintext)}")

    encrypted = aes_encrypt_128bit(key, plaintext.to_bytes(16, byteorder='big'))
    encrypted_int = int.from_bytes(encrypted, byteorder='big')
    print(f"E: {hex(encrypted_int)}")

if __name__ == "__main__":
    main()




"""
input:
30052e2033024357f4e329a288106c68
output:
54fed3d2116ea245418077101da57d7e

"""
