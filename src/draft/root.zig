// NOTE:
// to calculate the positions, we first need to know the sizes.
// hence, the layout pipeline should look somewhat as follows:
// 1. width calculation
// 2. x calculation
// 3. height calculation
// 4. y calculation

const std = @import("std");

pub const Allocator = std.mem.Allocator;

pub const Size = union(enum) {
    fill,
    px: f32,
};

pub const Position = struct { x: f32, y: f32 };

pub const Direction = enum { horizontal, vertical };

pub const ContainerProps = struct {
    position: Position = .{ .x = 0, .y = 0 },
    direction: Direction = .vertical,
    padding: Padding = .{},
    gap: f32 = 0,
    width: Size = .fill,
    height: Size = .fill,
};

pub const Padding = struct {
    left: f32 = 0,
    right: f32 = 0,
    top: f32 = 0,
    bottom: f32 = 0,
};

pub const NodeKind = enum {
    container,
};

pub const NodeProps = union(NodeKind) {
    container: ContainerProps,
};

pub const Layout = struct {
    x: f32 = 0,
    y: f32 = 0,
    width: f32 = 0,
    height: f32 = 0,

    // content size (intrinsic size before constraints)
    content_width: f32 = 0,
    content_height: f32 = 0,
};

pub const Constraints = struct {
    min_width: f32 = 0,
    max_width: f32 = std.math.inf(f32),
    min_height: f32 = 0,
    max_height: f32 = std.math.inf(f32),
};

pub const Node = struct {
    kind: NodeKind,
    props: NodeProps,
    text_content: ?[]const u8 = null,

    parent: ?*Node = null,
    children: std.ArrayList(*Node),

    layout: Layout = .{},
    constraints: Constraints = .{},

    pub fn computeLayout(self: *Node, available_width: f32, available_height: f32) void {
        // Pass 1: Calculate widths (top-down for constraints, bottom-up for content)
        self.computeWidths(available_width);

        _ = available_height;
    }
    //
    // pub fn computeWidths(self: *Node, available_width: f32) void {
    //     //
    //     // const inner_width = available_width - node.pro
    // }
};

pub const NodePool = struct {
    allocator: Allocator,
    nodes: std.ArrayList(*Node),

    pub fn init(allocator: Allocator) NodePool {
        return NodePool{
            .allocator = allocator,
            .nodes = std.ArrayList(*Node).init(allocator),
        };
    }

    pub fn deinit(self: *NodePool) void {
        for (self.nodes.items) |node| {
            node.children.deinit();
            self.allocator.destroy(node);
        }
        self.nodes.deinit();
    }

    pub fn acquire(self: *NodePool) *Node {
        const node = self.allocator.create(Node) catch @panic("OOM");
        self.nodes.append(node) catch @panic("OOM");
        return node;
    }
};

pub const Context = struct {
    allocator: Allocator,
    root: ?*Node = null,
    current: ?*Node = null,
    node_pool: NodePool,
    text_arena: std.heap.ArenaAllocator,

    pub fn init(allocator: Allocator) Context {
        return Context{
            .allocator = allocator,
            .node_pool = NodePool.init(allocator),
            .text_arena = std.heap.ArenaAllocator.init(allocator),
        };
    }

    pub fn deinit(self: *Context) void {
        self.text_arena.deinit();
        self.node_pool.deinit();
    }

    /// Clear the tree and start fresh.
    pub fn reset(self: *Context) void {
        // clear all nodes
        for (self.node_pool.nodes.items) |node| {
            node.children.deinit();
            self.allocator.destroy(node);
        }
        self.node_pool.nodes.clearRetainingCapacity();

        _ = self.text_arena.reset(.retain_capacity);

        self.root = null;
        self.current = null;
    }

    pub fn beginNode(self: *Context, kind: NodeKind, props: NodeProps) *Node {
        const node = self.node_pool.acquire();
        node.* = .{
            .kind = kind,
            .props = props,
            .children = std.ArrayList(*Node).init(self.allocator),
            .parent = self.current,
            .text_content = null,
        };

        if (self.current) |parent| {
            parent.children.append(node) catch @panic("OOM");
        } else {
            self.root = node;
        }

        self.current = node;
        return node;
    }

    pub fn endNode(self: *Context) void {
        if (self.current) |node| {
            self.current = node.parent;
        }
    }

    pub fn container(self: *Context, props: ContainerProps, comptime buildFn: ?fn (*Context) void) void {
        _ = self.beginNode(.container, .{ .container = props });
        if (buildFn) |build| build(self);
        self.endNode();
    }

    // pub fn text(self: *Context, string: []const u8, props: TextProps) void {
    //     var node = self.beginNode(.text, .{ .text = props });
    //     node.text_content = self.text_arena.allocator().dupe(u8, string) catch @panic("OOM");
    //     self.endNode();
    // }

    pub fn dumpTree(self: *Context) void {
        if (self.root) |r| dumpNode(r, 0);
    }

    fn dumpNode(node: *Node, indent: usize) void {
        for (0..indent) |_| std.debug.print("  ", .{});
        std.debug.print("{s}[", .{@tagName(node.kind)});
        switch (node.kind) {
            // .text => {
            //     if (node.text_content) |txt| std.debug.print(" \"{s}\",", .{txt});
            // },
            else => {},
        }
        switch (node.props) {
            .container => |props| {
                std.debug.print(" {any},", .{props.position});
                std.debug.print(" width: {any}, height: {any}", .{ props.width, props.height });
            },
        }
        std.debug.print("]\n", .{});
        for (node.children.items) |child| dumpNode(child, indent + 1);
    }

    pub fn computeNodeWidth(node: *Node) void {
        _ = node;
    }
};
