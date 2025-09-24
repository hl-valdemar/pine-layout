// TODO:
//
// implement different layout passes including:
// 1. width computation
// 2. x computation

const std = @import("std");

const Allocator = std.mem.Allocator;

pub const Context = struct {
    allocator: Allocator,
    nodes: std.ArrayList(*Node),
    root: ?*Node = null,
    current: ?*Node = null,

    pub fn init(allocator: Allocator) Context {
        return Context{
            .allocator = allocator,
            .nodes = std.ArrayList(*Node).empty,
        };
    }

    pub fn deinit(self: *Context) void {
        for (self.nodes.items) |node| {
            node.children.deinit(self.allocator);
            self.allocator.destroy(node);
        }
        self.nodes.deinit(self.allocator);
    }

    fn beginNode(self: *Context) *Node {
        const node_ptr = self.allocator.create(Node) catch @panic("OOM");
        node_ptr.* = .{
            .parent = self.current,
            .children = std.ArrayList(*Node).empty,
        };

        self.nodes.append(self.allocator, node_ptr) catch @panic("OOM"); // keep track for cleanup

        if (self.current) |parent| {
            parent.children.append(self.allocator, node_ptr) catch @panic("OOM");
        } else {
            self.root = node_ptr;
        }

        self.current = node_ptr;
        return node_ptr;
    }

    fn endNode(self: *Context) void {
        if (self.current) |node| {
            self.current = node.parent;
        }
    }
};

pub const Node = struct {
    props: Properties = .{}, // desired properties
    layout: Layout = .{}, // actual computed layout

    parent: ?*Node = null,
    children: std.ArrayList(*Node),

    pub fn computeWidth(self: *Node, available_width: f32) f32 {
        const width_this = self.props.margin.left + self.props.margin.right + self.props.padding.left + self.props.padding.right;

        var width_children: f32 = 0;
        for (self.children.items) |child| {
            width_children += child.computeWidth(available_width - width_this);
        }

        return width_this + width_children;
    }

    // pub fn computePosX(self: *Node, width: f32) f32 {
    //
    // }

    pub fn computeHeight(self: *Node, available_height: f32) f32 {
        const height_this = self.props.margin.top + self.props.margin.bottom + self.props.padding.top + self.props.padding.bottom;

        var height_children: f32 = 0;
        for (self.children.items) |child| {
            height_children += child.computeHeight(available_height - height_this);
        }

        return height_this + height_children;
    }
};

pub const Properties = struct {
    position: Position = .{},
    size: Size = .{},
    padding: Padding = .{},
    margin: Margin = .{},
    child_gap: f32 = 0,
    background_color: Color = .{},
};

pub const Position = struct {
    x: f32 = 0,
    y: f32 = 0,
};

pub const Size = struct {
    width: Length = .fill,
    height: Length = .fill,

    const fill: Size = .{
        .width = .fill,
        .height = .fill,
    };
};

pub const Length = union(enum) {
    fill: void,
    px: f32,
};

pub const Padding = struct {
    left: f32 = 0,
    right: f32 = 0,
    top: f32 = 0,
    bottom: f32 = 0,

    pub fn all(px: f32) Padding {
        return Padding{
            .left = px,
            .right = px,
            .top = px,
            .bottom = px,
        };
    }
};

pub const Margin = struct {
    left: f32 = 0,
    right: f32 = 0,
    top: f32 = 0,
    bottom: f32 = 0,

    pub fn all(px: f32) Margin {
        return Margin{
            .left = px,
            .right = px,
            .top = px,
            .bottom = px,
        };
    }
};

pub const Color = struct {
    r: f32 = 1,
    g: f32 = 1,
    b: f32 = 1,

    pub fn rgb(r: f32, g: f32, b: f32) Color {
        return Color{
            .r = r,
            .g = g,
            .b = b,
        };
    }

    pub fn hex(value: u24) Color {
        return Color{
            .r = ((value & 0xff0000) >> 16) / 256,
            .g = (value & 0x00ff00) >> 8,
            .b = (value & 0x0000ff),
        };
    }
};

pub const Layout = struct {};

test "node creation and cleanup" {
    var ctx = Context.init(std.testing.allocator);
    defer ctx.deinit();

    _ = ctx.beginNode();
    _ = ctx.beginNode();
    _ = ctx.beginNode();
    ctx.endNode();
    ctx.endNode();
    ctx.endNode();
}

test "compute width" {
    var ctx = Context.init(std.testing.allocator);
    defer ctx.deinit();

    const parent_margin = 5;
    const parent_padding = 3;
    const child1_padding = 4;
    const child2_margin = 2;
    const child2_padding = 2;

    var parent = ctx.beginNode();
    parent.props.size = .fill;
    parent.props.margin = .all(parent_margin);
    parent.props.padding = .all(parent_padding);

    var child1 = ctx.beginNode();
    child1.props.size = .fill;
    child1.props.padding = .all(child1_padding);

    var child2 = ctx.beginNode();
    child2.props.size = .fill;
    child2.props.margin = .all(child2_margin);
    child2.props.padding = .all(child2_padding);

    ctx.endNode(); // child2
    ctx.endNode(); // child1
    ctx.endNode(); // parent

    const available_width = 100;
    const computed_width = parent.computeWidth(available_width);

    std.debug.assert(computed_width ==
        (parent_margin + parent_padding) * 2 +
            child1_padding * 2 +
            (child2_margin + child2_padding) * 2);
}

test "compute height" {
    var ctx = Context.init(std.testing.allocator);
    defer ctx.deinit();

    const parent_margin = 5;
    const parent_padding = 3;
    const child1_padding = 4;
    const child2_margin = 2;
    const child2_padding = 2;

    var parent = ctx.beginNode();
    parent.props.size = .fill;
    parent.props.margin = .all(parent_margin);
    parent.props.padding = .all(parent_padding);

    var child1 = ctx.beginNode();
    child1.props.size = .fill;
    child1.props.padding = .all(child1_padding);

    var child2 = ctx.beginNode();
    child2.props.size = .fill;
    child2.props.margin = .all(child2_margin);
    child2.props.padding = .all(child2_padding);

    ctx.endNode(); // child2
    ctx.endNode(); // child1
    ctx.endNode(); // parent

    const available_height = 100;
    const computed_height = parent.computeHeight(available_height);

    std.debug.assert(computed_height ==
        (parent_margin + parent_padding) * 2 +
            child1_padding * 2 +
            (child2_margin + child2_padding) * 2);
}
