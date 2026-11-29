import std;
import os;


extern fn is_exe(path: u8&, path_len: i32) -> i32;




fn process(path: u8[:], level: i32) {
  var dir_list: const u8[:][>..<] = [];
  dir_list.push(path);

  loop {
    var out: u8[>..] = [];
    let old_path = dir_list.pop();
    list_dir(old_path, out);
    each_split(out, '\n') {
      if it.len > 0 {
        if is_dir(it) {
          var new_path: u8[>..] = [];
          new_path.append(old_path);
          new_path.push('/');
          new_path.append(it);
          dir_list.push(copy(new_path));

        }

      }
    }
  }

}


fn main() {
  process(".", 0);
}
