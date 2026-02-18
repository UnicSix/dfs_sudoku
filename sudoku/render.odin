package sudoku

import "core:fmt"
import "core:math"
import ry "vendor:raylib"

window_x :: 810
window_y :: 810
num_font: ry.Font

grid_lines: [8][2]line
num_pos: [81]ry.Vector2
num_cstr_arr :: []cstring{"", "1", "2", "3", "4", "5", "6", "7", "8", "9"}
width := cast(f32)window_x / 9
height := cast(f32)window_y / 9
refresh_rate: f32 = 0.0

line :: struct {
    start: ry.Vector2,
    end:   ry.Vector2,
}

DrawMode :: enum {
    USER_INPUT,
    DFS_UPDATE,
    VERIFY_SOLUTION,
}

game :: proc() {
    ry.InitWindow(window_x, window_y, "")
    defer ry.CloseWindow()

    // ry.SetTargetFPS(120)

    num_font = ry.LoadFont(
        "./font/CaskaydiaCoveNerdFontMono-SemiBold.ttf",
    )
    num_pos = gen_num_pos()
    board: [81]int = index_to_grid_id

    pz: [81]int = puzzle4
    tp_ans: [81]int
    ans: stack = {
        data = pz,
        size = 0,
    }
    focus_pos: ry.Vector2
    focus_slot := 0
    focused := false
    clear: ry.Color = {100, 100, 100, 255}
    focus_color := clear
    is_solving := false
    refresh_timer: f32 = 0
    push_num := 1

    grid_lines = gen_grid_line_vecs()
    for !ry.WindowShouldClose() {
        ry.BeginDrawing()
        ry.ClearBackground(ry.Color{100, 100, 100, 255})
        if ry.IsKeyPressed(ry.KeyboardKey.ENTER) {
            // enter dfs mode
            fmt.println("Start solving")
            focus_color = ry.BLUE
            is_solving = true
            // dfs_sudoku(&pz, &ans, &tp_ans)
        } else if ry.IsMouseButtonPressed(ry.MouseButton.LEFT) {
            // enter user input mode
            focused = true
            focus_pos = normalize_pos_2_grid(ry.GetMousePosition())
            focus_slot = focus_pos_2_slot(focus_pos)
            focus_color = ry.RED
            fmt.printfln(
                "focused slot: {}, value: {}",
                focus_slot,
                ans.data[focus_slot],
            )
        } else if is_solving {
            // if not solved yet, stay stay in dfs mode
            refresh_timer += ry.GetFrameTime()
            if refresh_timer >= refresh_rate {
                refresh_timer = 0
                push_num, is_solving = dfs_sudoku(&pz, &ans, &tp_ans, push_num)
            }
            pos_index := ans.size-1 >= 0 ? ans.size-1 : 0
            focus_pos = normalize_pos_2_grid(num_pos[pos_index])
        }
        draw_highlight(focus_pos, focus_color)
        draw_grid_lines()
        draw_sudoku_update(&ans.data)
        ry.EndDrawing()
    }
}

draw_grid_lines :: proc() {
    thick: f32 = 3.0
    color := ry.BLACK
    for &l, i in grid_lines {
        // if i % 3 == 2 do color = ry.RED
        // else do color = ry.BLACK
        if i % 3 == 2 do thick = 5.0
        else do thick = 3.0
        ry.DrawLineEx(l[0].start, l[0].end, thick, color)
        ry.DrawLineEx(l[1].start, l[1].end, thick, color)
    }
}

draw_sudoku_update :: proc(board: ^[81]int) {
    cstr_num := num_cstr_arr
    for &pos, i in num_pos {
        ry.DrawTextEx(num_font, cstr_num[board[i]], pos, 56, 0, ry.BLACK)
    }
}

draw_highlight :: proc(pos: ry.Vector2, color: ry.Color) {
    ry.DrawRectangle(cast(i32)pos.x, cast(i32)pos.y, 90, 90, color)
}

gen_num_pos :: proc() -> [81]ry.Vector2 {
    width: f32 = window_x / 9
    height: f32 = window_y / 9
    pos: [81]ry.Vector2
    for x in 0 ..< 9 {
        for y in 0 ..< 9 {
            pos[x * 9 + y] = ry.Vector2 {
                height * (cast(f32)y + 0.35),
                width * (cast(f32)x + 0.20),
            }
        }
    }
    return pos
}

gen_grid_line_vecs :: proc() -> [8][2]line {
    grid_lines: [8][2]line
    width: f32 = window_x / 9
    height: f32 = window_y / 9

    for i in 0 ..< 8 {
        grid_lines[i][0] = line {
            ry.Vector2{cast(f32)(i + 1) * width, 0},
            ry.Vector2{cast(f32)(i + 1) * width, window_y},
        }
        grid_lines[i][1] = line {
            ry.Vector2{0, cast(f32)(i + 1) * height},
            ry.Vector2{window_x, cast(f32)(i + 1) * height},
        }
    }
    return grid_lines
}

normalize_pos_2_grid :: proc(pos: ry.Vector2) -> ry.Vector2 {
    normal_pos := ry.Vector2 {
        pos.x - math.mod(pos.x, width),
        pos.y - math.mod(pos.y, height),
    }
    return normal_pos
}

focus_pos_2_slot :: proc(normal_pos: ry.Vector2) -> int {
    slot: int =
        cast(int)(normal_pos.x / width) +
        cast(int)(normal_pos.y / height * 9)
    fmt.printfln("Slot: {}", slot)
    return slot
}
