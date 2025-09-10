const std = @import("std");
const layout = @import("pine-layout");

const Context = layout.Context;

pub fn buildUI(ctx: *Context) void {
    ctx.container(.{
        .direction = .vertical,
        .padding = .{ .all = 20 },
        .width = .fill,
        .height = .fill,
    }, struct {
        fn build(c: *Context) void {
            // header
            c.container(.{
                .direction = .horizontal,
                .height = .{ .px = 60 },
                .padding = .{ .symmetric = .{ .h = 15, .v = 10 } },
            }, struct {
                fn build(c2: *Context) void {
                    c2.text("My App", .{ .size = 24, .weight = .bold });
                    c2.box(.{ .width = .fill }); // acts like a spacer
                    c2.text("Settings", .{});
                }
            }.build);

            // content
            c.container(.{
                .direction = .horizontal,
                .gap = 20,
                .height = .fill,
            }, struct {
                fn build(c2: *Context) void {
                    // sidebar
                    c2.container(.{
                        .width = .{ .px = 250 },
                        .padding = .{ .all = 10 },
                    }, struct {
                        fn build(c3: *Context) void {
                            c3.text("Navigation", .{});
                        }
                    }.build);

                    // main content
                    c2.container(.{
                        .width = .fill,
                    }, struct {
                        fn build(c3: *Context) void {
                            for (0..3) |_| {
                                c3.text("Content goes here", .{});
                            }
                        }
                    }.build);
                }
            }.build);
        }
    }.build);
}

pub fn main() void {
    var gpa = std.heap.DebugAllocator(.{}).init;
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var ctx = Context.init(allocator);
    defer ctx.deinit();

    buildUI(&ctx);

    ctx.dumpTree();
}
