// const std = @import("std");
// const layout = @import("pine-layout");
//
// const Context = layout.Context;
//
// pub fn buildUI(ctx: *Context) void {
//     ctx.container(.{
//         .direction = .vertical,
//         .padding = .{
//             .left = 20,
//             .right = 20,
//             .top = 20,
//             .bottom = 20,
//         },
//         .width = .fill,
//         .height = .fill,
//     }, struct {
//         fn build(c: *Context) void {
//             // header
//             c.container(.{
//                 .direction = .horizontal,
//                 .height = .{ .px = 60 },
//                 .padding = .{
//                     .left = 10,
//                     .right = 10,
//                     .top = 15,
//                     .bottom = 15,
//                 },
//             }, null);
//
//             // content
//             c.container(.{
//                 .direction = .horizontal,
//                 .gap = 20,
//                 .height = .fill,
//             }, struct {
//                 fn build(c2: *Context) void {
//                     // sidebar
//                     c2.container(.{
//                         .width = .{ .px = 250 },
//                         .padding = .{
//                             .left = 10,
//                             .right = 10,
//                             .top = 10,
//                             .bottom = 10,
//                         },
//                     }, null);
//
//                     // main content
//                     c2.container(.{
//                         .width = .fill,
//                     }, null);
//                 }
//             }.build);
//         }
//     }.build);
// }
//
// pub fn main() void {
//     var gpa = std.heap.DebugAllocator(.{}).init;
//     defer _ = gpa.deinit();
//     const allocator = gpa.allocator();
//
//     var ctx = Context.init(allocator);
//     defer ctx.deinit();
//
//     buildUI(&ctx);
//
//     ctx.dumpTree();
// }
