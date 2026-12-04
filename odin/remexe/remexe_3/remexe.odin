package remexe_3


import "core:os"
import "core:strings"
import "core:container/queue"
import "core:fmt"


writer: strings.Builder


check_extension :: proc(path: string) -> bool {
    sh := strings.index(path, ".sh")
    if sh == -1 {
        return true
    }
    return false
}



process :: proc(path: string) {
    q: queue.Queue(string)
    queue.init(&q)
    queue.push(&q, strings.clone(path))

    for q.len != 0 {
        cur := queue.pop_back(&q)
        strings.write_string(&writer, "Process dir: ")
        strings.write_string(&writer, cur)
        strings.write_byte(&writer, '\n')
        defer delete(cur)
        fi, _ := os.read_all_directory_by_path(cur, context.allocator)
        defer os.file_info_slice_delete(fi, context.allocator)

        for f in fi {
            if f.name[0] == '.' {continue}
            if f.type == .Directory {
                queue.push(&q, strings.clone(f.fullpath))
                continue
            } else if f.type == .Regular {
                if .Execute_User in f.mode {
                    if check_extension(f.name) {
                        os.remove(f.fullpath)
                        strings.write_string(&writer, "Delete executable: ")
                        strings.write_string(&writer, f.fullpath)
                        strings.write_byte(&writer, '\n')
                    }
                }
            }
        }


    }

}



main :: proc() {
    strings.builder_init(&writer)
    process(".")
    fmt.print(strings.to_string(writer))
    strings.builder_destroy(&writer)
}
