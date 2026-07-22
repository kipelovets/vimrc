local M = {}
local utils = require("my.utils")

M.copy_class_name = function()
    local bufnr = vim.api.nvim_get_current_buf()
    local language_tree = vim.treesitter.get_parser(bufnr, "php")
    local syntax_tree = language_tree:parse()
    local root = syntax_tree[1]:root()

    local get_node = function(sexpr)
        local query = vim.treesitter.query.parse('php', sexpr)
        for _, capture in query:iter_captures(root, bufnr, 0, -1) do
            local text = vim.treesitter.get_node_text(capture, bufnr)
            if text then
                return text
            end
        end
        return ""
    end

    local ns = get_node '(namespace_definition (namespace_name) @ns)'
    local class = get_node '(class_declaration name:(name) @ns)'
    local interface = get_node '(interface_declaration name:(name) @ns)'
    local enum = get_node '(enum_declaration name:(name) @ns)'
    local result = ns .. '\\' .. (class ~= "" and class or (interface ~= "" and interface or enum))
    vim.fn.setreg('+', result)
    print("Classname copied: " .. result)
end

M.copy_method_name = function()
    local bufnr = vim.api.nvim_get_current_buf()

    -- Given a node, find the nearest ancestor (starting at itself) whose
    -- type matches one of the given Lua patterns, then return its name.
    local function find_named_ancestor(start_node, patterns)
        local node = start_node
        while node do
            local t = node:type()
            for _, pat in ipairs(patterns) do
                if t:match(pat) then
                    local name_node = node:field('name')[1]

                    if not name_node then
                        for child in node:iter_children() do
                            if child:named() then
                                local ct = child:type()
                                if ct == 'name' or ct == 'identifier'
                                    or ct == 'property_identifier' or ct == 'field_identifier'
                                    or ct == 'type_identifier' then
                                    name_node = child
                                    break
                                end
                            end
                        end
                    end

                    if name_node then
                        return vim.treesitter.get_node_text(name_node, bufnr), node
                    end
                end
            end
            node = node:parent()
        end
        return nil, nil
    end

    local cursor_node = vim.treesitter.get_node()
    if not cursor_node then
        print("No treesitter node found under cursor")
        return
    end

    -- 1. Find the enclosing method/function
    local method_name, method_node = find_named_ancestor(cursor_node, { 'method', 'function' })
    if not method_name then
        print("No enclosing method/function found")
        return
    end

    -- 2. From the method node's parent upward, find the enclosing type
    local type_name = find_named_ancestor(
        method_node:parent(),
        { 'class', 'interface', 'struct', 'trait', 'enum', 'impl' }
    )

    local result = type_name and (type_name .. '::' .. method_name) or method_name

    vim.fn.setreg('+', result)
    print("Copied: " .. result)
end

vim.api.nvim_create_user_command('PhpJsonToArray', function(args)
    local line_start = 0
    local line_end = -1

    if args.range > 0 then
        line_start = args.range.line1
        line_end = args.range.line2
    end

    local lines = vim.api.nvim_buf_get_lines(0, line_start, line_end, false)

    for i, line in ipairs(lines) do
        lines[i] = line:gsub("{", "[")
        :gsub("}", "]")
        :gsub(":", " =>")
    end

    vim.api.nvim_buf_set_lines(0, line_start, line_end, false, lines)
end, { range = true })

vim.api.nvim_create_user_command('PhpArrayToJson', function(args)
    local line_start = 0
    local line_end = -1

    if args.range > 0 then
        line_start = args.range.line1
        line_end = args.range.line2
    end

    local lines = vim.api.nvim_buf_get_lines(0, line_start, line_end, false)

    for i, line in ipairs(lines) do
        lines[i] = line:gsub("%[", "{")
        :gsub("%]", "}")
        :gsub("=>", ":")
        :gsub("'", '"')
    end

    vim.api.nvim_buf_set_lines(0, line_start, line_end, false, lines)
end, { range = true })

M.open_service = function(name)
    if nil == name then
        name = utils.get_visual_selection()
    end
    local output = vim.fn.system { 'grep', 'service id="' .. name .. '"', 'AppKernelDevDebugContainer.xml' }
    local _, _, className = string.find(output, 'class="([^"]+)"')
    if nil == className then
        vim.notify("PHP class not found for service " .. name, vim.log.levels.ERROR)
        return
    end
    local fileName = "src/" .. className:gsub("\\", "/") .. ".php"
    vim.print(name .. " -> " .. fileName)

    vim.cmd("e " .. fileName)
end

return M
