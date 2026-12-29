syn match gitKeyword "^gpg:"  contained containedin=gitHead skipwhite contains=@NoSpell

syn match gitSignatureGood "^Good \"git\" signature for .*$" contained containedin=gitHead skipwhite contains=@NoSpell
syn match gitSignatureUndefined "^Good \"git\" signature with .*$" contained containedin=gitHead skipwhite contains=@NoSpell
syn match gitSignatureUntrusted "^No principal matched\.$" contained containedin=gitHead skipwhite contains=@NoSpell
syn match gitSignatureBad "^Signature verification failed: .*$" contained containedin=gitHead skipwhite contains=@NoSpell
syn match gitSignatureUnknown "^Could not verify signature\.$" contained containedin=gitHead skipwhite contains=@NoSpell

syn match gitSignaturePrincipal "!\?[a-zA-Z0-9.*?_+-]\+@[a-zA-Z0-9.*?-]\+" contained containedin=gitSignatureGood skipwhite contains=@NoSpell
syn match gitSignatureKeyType " with \zs\S\+\ze key " contained containedin=gitSignatureGood,gitSignatureUndefined skipwhite contains=@NoSpell
syn match gitSignatureKeyFingerprint "SHA256:.*$" contained containedin=gitSignatureGood,gitSignatureUndefined skipwhite contains=@NoSpell

hi def link gitSignatureGood DiagnosticOK
hi def link gitSignatureUndefined DiagnosticInfo
hi def link gitSignatureUntrusted DiagnosticWarn
hi def link gitSignatureBad DiagnosticError
hi def link gitSignatureUnknown Error

hi def link gitSignaturePrincipal gitEmail
hi def link gitSignatureKeyType Type
hi def link gitSignatureKeyFingerprint String
