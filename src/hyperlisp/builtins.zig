const std = @import("std");
const Value = @import("values.zig").Value;
const Ast = @import("Parser.zig").Ast;
const Env = @import("Env.zig");
const log = std.log.scoped(.builtins);

pub const NativeFnError = error{
    InvalidArgs,
    BadArity,
    DivideByZero,
    Unknown,
} || std.mem.Allocator.Error;
pub const NativeFn = *const fn (env: *Env, args: Ast) NativeFnError!Value;

pub fn add(env: *Env, args: Ast) NativeFnError!Value {
    _ = env;
    if (args.tree.len < 2) {
        return error.BadArity;
    }

    var sum = args.tree.get(0);
    for (1..args.tree.len) |arg_i| {
        const arg = args.tree.get(arg_i);
        switch (arg.tag) {
            .int => {
                switch (sum.tag) {
                    .int => sum.data.int += arg.data.int,
                    .float => sum.data.float += @floatFromInt(arg.data.int),
                    else => return error.InvalidArgs,
                }
            },
            .float => {
                switch (sum.tag) {
                    .int => sum = Value{
                        .tag = .float,
                        .data = .{
                            .float = @as(f64, @floatFromInt(sum.data.int)) + arg.data.float,
                        },
                    },
                    .float => sum.data.float += arg.data.float,
                    else => return error.InvalidArgs,
                }
            },
            else => return error.InvalidArgs,
        }
    }
    return sum;
}

pub fn sub(env: *Env, args: Ast) NativeFnError!Value {
    _ = env;
    if (args.tree.len < 2) {
        return error.BadArity;
    }

    var sum = args.tree.get(0);
    for (1..args.tree.len) |arg_i| {
        const arg = args.tree.get(arg_i);
        switch (arg.tag) {
            .int => {
                switch (sum.tag) {
                    .int => sum.data.int -= arg.data.int,
                    .float => sum.data.float -= @floatFromInt(arg.data.int),
                    else => return error.InvalidArgs,
                }
            },
            .float => {
                switch (sum.tag) {
                    .int => sum = Value{
                        .tag = .float,
                        .data = .{
                            .float = @as(f64, @floatFromInt(sum.data.int)) - arg.data.float,
                        },
                    },
                    .float => sum.data.float -= arg.data.float,
                    else => return error.InvalidArgs,
                }
            },
            else => return error.InvalidArgs,
        }
    }
    return sum;
}

pub fn mul(env: *Env, args: Ast) NativeFnError!Value {
    _ = env;
    if (args.tree.len < 2) {
        return error.BadArity;
    }

    var sum = args.tree.get(0);
    for (1..args.tree.len) |arg_i| {
        const arg = args.tree.get(arg_i);
        switch (arg.tag) {
            .int => {
                switch (sum.tag) {
                    .int => sum.data.int *= arg.data.int,
                    .float => sum.data.float *= @floatFromInt(arg.data.int),
                    else => return error.InvalidArgs,
                }
            },
            .float => {
                switch (sum.tag) {
                    .int => sum = Value{
                        .tag = .float,
                        .data = .{
                            .float = @as(f64, @floatFromInt(sum.data.int)) * arg.data.float,
                        },
                    },
                    .float => sum.data.float *= arg.data.float,
                    else => return error.InvalidArgs,
                }
            },
            else => return error.InvalidArgs,
        }
    }
    return sum;
}

pub fn div(env: *Env, args: Ast) NativeFnError!Value {
    _ = env;
    if (args.tree.len < 2) {
        return error.BadArity;
    }

    var sum = args.tree.get(0);
    for (1..args.tree.len) |arg_i| {
        const arg = args.tree.get(arg_i);
        switch (arg.tag) {
            .int => {
                if (arg.data.int == 0) {
                    return error.DivideByZero;
                }
                switch (sum.tag) {
                    .int => sum.data.int = @divTrunc(sum.data.int, arg.data.int),
                    .float => sum.data.float /= @floatFromInt(arg.data.int),
                    else => return error.InvalidArgs,
                }
            },
            .float => {
                if (arg.data.float == 0.0) {
                    return error.DivideByZero;
                }
                switch (sum.tag) {
                    .int => sum = Value{
                        .tag = .float,
                        .data = .{
                            .float = @as(f64, @floatFromInt(sum.data.int)) / arg.data.float,
                        },
                    },
                    .float => sum.data.float /= arg.data.float,
                    else => return error.InvalidArgs,
                }
            },
            else => return error.InvalidArgs,
        }
    }
    return sum;
}

pub fn def(env: *Env, args: Ast) NativeFnError!Value {
    if (args.tree.len != 3) {
        log.debug("Bad arity: {d}", .{args.tree.len});
        return error.BadArity;
    }
    const first = args.tree.get(0);
    log.debug("First arg: {any}", .{first});
    const name = args.tree.get(1);
    log.debug("name arg: {any}", .{name});
    const value = args.tree.get(2);
    log.debug("value arg: {any}", .{value});
    if (name.tag != .symbol) {
        return error.InvalidArgs;
    }
    switch (value.tag) {
        .int => try env.addSymbol(i64, name.data.symbol.id, value.data.int),
        .float => try env.addSymbol(f64, name.data.symbol.id, value.data.float),
        else => return error.InvalidArgs,
    }
    return Value.Nil;
}
