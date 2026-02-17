package sodoku

import "core:os"
import "core:fmt"

print_sudoku :: proc(sudoku: [81]int) {
    for val, i in sudoku {
        fmt.print(val)
        if i % 3 == 2 {
            fmt.print(" ")
        }
        if i % 9 == 8 {
            fmt.printfln("")
        }
        if i % 27 == 26 {
            fmt.println()
        }
    }
    fmt.printfln("=================")
}

index_to_grid_id: [81]int = {
	0, 0, 0, 1, 1, 1, 2, 2, 2,
	0, 0, 0, 1, 1, 1, 2, 2, 2,
	0, 0, 0, 1, 1, 1, 2, 2, 2,
	3, 3, 3, 4, 4, 4, 5, 5, 5,
	3, 3, 3, 4, 4, 4, 5, 5, 5,
	3, 3, 3, 4, 4, 4, 5, 5, 5,
	6, 6, 6, 7, 7, 7, 8, 8, 8,
	6, 6, 6, 7, 7, 7, 8, 8, 8,
	6, 6, 6, 7, 7, 7, 8, 8, 8,
}

grid_id_to_pos : [9][9]int = {
    { 0, 1,  2,  9,  10, 11, 18, 19, 20},
    { 3, 4,  5,  12, 13, 14, 21, 22, 23},
    { 6, 7,  8,  15, 16, 17, 24, 25, 26},

    {27, 28, 29, 36, 37, 38, 45, 46, 47},
    {30, 31, 32, 39, 40, 41, 48, 49, 50},
    {33, 34, 35, 42, 43, 44, 51, 52, 53},

    {54, 55, 56, 63, 64, 65, 72, 73, 74},
    {57, 58, 59, 66, 67, 68, 75, 76, 77},
    {60, 61, 62, 69, 70, 71, 78, 79, 80},
}

get_grid_slice :: proc(grid_id: int, board: ^[81]int) -> [3][]int {
    // id == 0, slice position : 0, 1, 2, 9, 10, 11, 18, 19, 20
    grid: [3][]int
    grid[0] = board[grid_id_to_pos[grid_id][0]:grid_id_to_pos[grid_id][2]+1]
    grid[1] = board[grid_id_to_pos[grid_id][3]:grid_id_to_pos[grid_id][5]+1]
    grid[2] = board[grid_id_to_pos[grid_id][6]:grid_id_to_pos[grid_id][8]+1]
    return grid
}

isValidInGrid :: proc(grid: [3][]int, push_num: int) -> bool {
    for col in grid {
        for val in col {
            fmt.print(val, " ")
        }
    }
    fmt.printfln("")

    for col in grid {
        for val in col {
            if val == push_num {
                fmt.printfln("invalid in grid: {}", val)
                return false
            }
        }
    }
    return true;
}

isValidIn1D :: proc(arr: []int, push_num: int) -> bool {
    for val in arr {
        fmt.print(val, " ")
    }
    fmt.println()
    for val in arr {
        if val == push_num {
            fmt.printfln("invalid in line: {}", val)
            return false
        }
    }
    return true;
}

stack :: struct {
    data: [81]int,
    size: int
}

transpose_1 :: proc(src: ^[81]int) -> [81]int {
    dst : [81]int
    for val, index in src {
        tp_index := (index%9)*9 + index/9
        dst[tp_index] = val
    }
    return dst
}
transpose_2 :: proc(src: ^[81]int, dst: ^[81]int) {
    tp_index := 0
    for val, index in src {
        tp_index = (index%9)*9 + index/9
        dst[tp_index] = val
    }
}

transpose :: proc {
    transpose_1,
    transpose_2,
}

skip :: proc(s: ^stack) -> int {
    if s.size == -1 {
        fmt.printfln("Stack empty!")
        os.exit(1)
    }
    skip := s.data[s.size-1]
    s.size -= 1
    fmt.printfln("skip: {}, size: {}", skip, s.size)
    return skip
}

pop :: proc(s: ^stack) -> int {
    if s.size == -1 {
        fmt.printfln("Stack empty!")
        os.exit(1)
    }
    pop := s.data[s.size-1]
    s.data[s.size-1] = 0
    s.size -= 1
    fmt.printfln("Pop: {}, size: {}", pop, s.size)
    return pop
}

push :: proc(val: int, s: ^stack) {
    if s.size >= len(s.data){
        fmt.printfln("Exceeded stack max size")
        return
    }
    s.size += 1
    s.data[s.size-1] = val
}

top :: proc(s: ^stack) -> int{
    if s.size == 0 {
        fmt.println("Stack empty!")
        return -1;
    }
    return s.data[s.size-1]
}

sudoku :: proc(pz: ^[81]int) -> [81]int {
    ans: stack = {
        data = pz^,
        size = 0,
    }
    tp_ans := transpose(pz)
    index := &ans.size
    push_num := 1
    for index^<81 {
        if pz[index^] != 0 {
            fmt.printfln("Push from puzzle: {}", pz[index^])
            push(pz[index^], &ans)
            continue
        }
        else if pz[index^] == 0 && push_num <= 9 {
            // push until illegal
            grid_id := index_to_grid_id[index^]
            grid := get_grid_slice(grid_id, &ans.data)
            tp_index_head := index^%9*9;
            tp_index_tail := index^%9*9+9;
            // fmt.printfln("tp line: {},{}", tp_index_head, tp_index_tail)
            // fmt.println(ans.data[(index^/9)*9:(index^/9)*9+9])
            // fmt.println(tp_ans[tp_index_head: tp_index_tail])
            for push_num <= 9 {
                if isValidInGrid(grid, push_num) &&
                    isValidIn1D(ans.data[(index^/9)*9:(index^/9)*9+9], push_num) &&
                    isValidIn1D(tp_ans[tp_index_head:tp_index_tail], push_num) {
                    fmt.println("Pushing: ", push_num)
                    push(push_num, &ans)
                    push_num = 1 // reset for pushing to next slot
                    break
                }
                push_num += 1
            }
        }
        // pop until legal
        for push_num > 9 {
            for pz[index^-1] != 0 {
                fmt.printfln("Pop from puzzle: {}, index: {}", top(&ans), index^)
                _ = skip(&ans)
            }
            fmt.printfln("Pop from temp solution: {}, index: {}", top(&ans), index^)
            push_num = pop(&ans) + 1
        }
        transpose(&ans.data, &tp_ans)
        print_sudoku(ans.data)
        fmt.printfln("")
    }
    return ans.data
}
