---
area: docx
severity: friction
quill: press_release
title: A headline opens in italic when the upright and italic cuts of an optical-size family are both embedded
---
The nameplate and the headline are Newsreader 72pt Medium, and the "&" of the name was Newsreader 72pt Medium Italic. The Word file's XML asks for no italic on the headline, yet LibreOffice shows the whole nameplate and headline in italic. With the italic cut out of the document (an upright ampersand) both are upright. Not tried in Word itself.

Expected: either cut embedded under a slot no reader confuses, or a `docx::` note. The quill gave up its italic ampersand.
