local M = {}

M.hover = require("toolbox.hover")

function M.setup(opts)
	opts = opts or {}

	M.hover.setup(opts)
end

return M
