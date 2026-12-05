syntax match gitcommitIssue "\(^\|\s\|/\|(\)\zs#\d\{1,4}\>"
syntax match gitcommitUsername "\(^\|\s\|(\)\zs@\(\w\|\d\|\.\|-\)\{1,15}\>"
syntax match gitcommitAbbreviatedHash "\<[0-9a-f]\{7,12}\>"

highlight def link gitcommitIssue @markup.link
highlight def link gitcommitUsername @markup.strong
highlight def link gitcommitAbbreviatedHash gitcommitHash
