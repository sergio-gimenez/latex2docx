--- cleanup.lua - Pandoc Lua filter for cleaner LaTeX-to-DOCX conversion
---
--- Removes common LaTeX artifacts that don't belong in a Word export:
---   - \todo{} margin notes (todonotes package)
---   - Word count macros
---   - Inline review comments (\sergio{}, \maryan{}, etc.)
---   - Empty paragraphs and images from failed TikZ rendering

--- Drop images that pandoc cannot convert (e.g. TikZ-generated SVGs)
function Image(_)
  return {}
end

--- Phrases that indicate LaTeX-only content to strip
local drop_phrases = {
  "Word count:",
  "word count unavailable",
  "Word count unavailable",
}

--- Check if a stringified block should be removed
local function should_drop(text)
  local normalized = text:gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
  if normalized == "" then
    return true
  end
  for _, phrase in ipairs(drop_phrases) do
    if normalized:find(phrase, 1, true) then
      return true
    end
  end
  return false
end

--- Remove inline \todo{} notes rendered as Span elements with a class
function Span(el)
  if el.classes and el.classes:includes("todo") then
    return {}
  end
  return el
end

--- Remove paragraphs that are empty or contain only drop-phrase content
function Para(el)
  if should_drop(pandoc.utils.stringify(el)) then
    return {}
  end
  return el
end

--- Same for Plain blocks
function Plain(el)
  if should_drop(pandoc.utils.stringify(el)) then
    return {}
  end
  return el
end
