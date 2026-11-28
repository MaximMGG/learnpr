package json_write_test

import "core:fmt"
import "core:os"
import "core:encoding/json"
import "core:strings"


main :: proc() {
    file, file_ok := os.open("config.json", {.Read})
    if file_ok != nil {
        fmt.eprintln("Can't open file")
        os.exit(1)
    }

    tmp_buf: [512]u8
    read_bytes, _ := os.read(file, tmp_buf[:])
    if read_bytes <= 0 {
        fmt.eprintln("Read error")
        os.exit(1)
    }
    os.close(file)

    val, val_ok := json.parse(tmp_buf[:read_bytes])
    if val_ok != nil {
        fmt.eprintln("parse json error")
        os.exit(1)
    }

    low_profit := &val.(json.Object)["low_profit"]
    low_profit^ = f64(99.1)

    symbols := &val.(json.Object)["symbols"]
    append(&symbols.(json.Array), strings.clone("AAAAAA"))


    file, file_ok = os.open("config.json", {.Trunc, .Write}, {.Read_User, .Write_User})
    data, data_err := json.marshal(val)
    if data_err != nil {
        fmt.eprintln("Json marshal error")
    }
    write_bytes, _ := os.write(file, data)
    if write_bytes != len(data) {
        fmt.eprintln("Write bytes error")
    }
    os.close(file)
    json.destroy_value(val)
}
