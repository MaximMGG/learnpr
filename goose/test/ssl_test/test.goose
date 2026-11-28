
import std;
import ffi;


type ptr = u64;

extern "crypto" {
    fn SHA256(d: const u8&, n: u64, md: u8&) -> u64;
}

extern "ssl" {
    fn OpenSSL_version(t: i32) -> u64;
    fn OPENSSL_init_ssl(opts: u64, settings: u64);
    fn TLS_client_method() -> ptr;
    fn SSL_CTX_new(method: ptr) -> ptr;
    fn SSL_set_fd(ssl: ptr, fd: i32) -> i32;
    fn SSL_connect(ssl: ptr) -> i32;
    fn SSL_CTX_free(ctx: ptr);
    fn SSL_free(ssl: ptr);
    fn ERR_get_error() -> u64;
    fn ERR_error_string_n(e: u64, buf: u8&, len: u64);
    fn SSL_write(ssl: ptr, buf: ptr, num: i32) -> i32;
    fn SSL_ctrl(ssl: ptr, cmd: i32, larg: i64, parg: ptr) -> i64;
    fn HMAC(evp_md: ptr, key: ptr, key_len: i32, data: u8&, data_len: i64, md:
    u8&, md_len: i32&) -> ptr;
    fn EVP_sha256() -> ptr;
}

fn SSL_print_errors() {
    var buf: u8[] = [0; 256];
    loop {
        let err = ERR_get_error();
        if err == 0 {break;}
        ERR_error_string_n(err, buf[0], 256);
        print("OpenSSL error: ", ffi::cstr(buf[0]));
    }
}


fn main() {
    OPENSSL_init_ssl(0, 0);
    let ver_ptr = OpenSSL_version(0);
    print("Library: ", ffi::cstr(ver_ptr));

    let input = "Hello goose";
    var digest: u8[32] = [0; 32];

    let res = SHA256(input[0], input.len as u64, digest[0]);
    assert(res != 0);

    var hex: u8[>..] = [];
    let digits = "0123456789abcdef";
    for b in digits {
        hex.push(digits[(b >> 4) as i64]);
        hex.push(digits[(b & 0x0F) as i64]);
    }
    print("SHA-256: ", hex);

}
