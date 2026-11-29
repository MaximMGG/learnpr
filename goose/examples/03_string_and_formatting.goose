import std;

struct Person {
    name: u8[..16], 
    age: i32
}

fn format(out: u8[>..]&, p: Person) {
    format(out, p.name, " (", p.age, ")");
}



fn main() {
    var s: u8[>..] = [];
    s.append("Hello");
    s.push(',');
    s.push(' ');
    format(s, "world! ", 6 * 7, " ", 2.5);
    print(s, " [", s.len, " bytes]");

    let joined = str("pi=", 3.14159, " e=", 2.71828);
    print(joined);

    var t: u8[>..] = [];
    format_int(t, 255, 16, 4, '0');
    t.push(' ');
    format_int(t, 255, 2, 8, ' ');
    t.push(' ');
    format_flt(t, 2.0 / 3.0, 2);
    print(t);

    let line = " key = some value ";
    let body = trim(line);
    let eq = find(body, "=");
    let key = trim(body[..eq]);
    let value = trim(body[eq + 1..]);
    print("'", body, "' > '", key, "' / '", value, "'");
    print(starts_with(body, "key"), " ", ends_with(body, "value"), " ",
    find(body, "zzz"));

    let csv = "alice,30,paris,,bob,25";
    let parts = split(csv, ',');
    print(parts.len, " parts: ", parts);
    var upper: u8[>..] = [];
    each_split("one two  tree", ' ') {
        if it.len > 0 {
            upper.append(it);
            to_upper(upper[^it.len..]);
            upper.push('|');
        }
    };
    print(upper);
    var out: u8[>..] = [];
    join(out, parts, " | ");
    print(out);



}
