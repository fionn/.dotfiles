vim.cmd.compiler("tex")

-- Setting the compiler to "tex" will cause Vim to check if there's a Makefile
-- present. If there is, it won't change makeprg, which is what we want. If
-- not, it sets the compiler to "latex -interaction=nonstopmode" which doesn't
-- really do what I want, it expects a parameter and produces DVI output. For
-- non-serious documents (i.e. ones without a Makefile), I generally want to
-- compile with pdflatex and the source is the document I'm editing, so replace
-- makeprg to have :make with no arguments compile the current buffer to a PDF.
---@diagnostic disable-next-line: param-type-mismatch
if vim.split(vim.opt.makeprg:get(), " ")[1] == "latex" then
    vim.opt_local.makeprg = "pdflatex -no-shell-escape -interaction=nonstopmode %"
end

-- Conceal everything except superscripts and subscripts (when conceal is
-- enabled). We omit superscripts and subscripts because they can contain
-- contents that can't be rendered as superscript or subscript, which looks
-- weird when in the middle of content that can, and additionally doesn't get
-- transformed into Greek (if relevant).
vim.g.tex_conceal = "abdmg"
