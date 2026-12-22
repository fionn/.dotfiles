syntax match gitcommitIssue "\(^\|\s\|/\|(\)\zs#\d\{1,4}\>"
syntax match gitcommitUsername "\(^\|\s\|(\)\zs@\(\w\|\d\|\.\|-\)\{1,15}\>"
syntax match gitcommitAbbreviatedHash "\<[0-9a-f]\{7,12}\>"
syn region gitcommitCodeBlock start="^\n\( \{4,}\|\t\)" end="^\ze \{,3}\S.*$" keepend
syn region gitcommitBlockquote start="^\n\(>\)" end="^\ze\%(>\)\@!" contains=@Spell keepend

highlight def link gitcommitIssue @markup.link
highlight def link gitcommitUsername @markup.strong
highlight def link gitcommitAbbreviatedHash gitcommitHash
highlight def link gitcommitCodeBlock @markup.raw.block
highlight def link gitcommitBlockquote @markup.quote
