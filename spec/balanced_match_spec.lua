-- spec/balanced_spec.lua

local mod = require("balanced_match")
local balanced = mod.balanced or mod

describe("balanced", function()
  it("matches nested braces", function()
    assert.are.same({
      start = 4,
      ["end"] = 13,
      pre = "pre",
      body = "in{nest}",
      post = "post",
    }, balanced("{", "}", "pre{in{nest}}post"))
  end)

  it("matches deepest valid opening when many opens appear first", function()
    assert.are.same({
      start = 9,
      ["end"] = 12,
      pre = "{{{{{{{{",
      body = "in",
      post = "post",
    }, balanced("{", "}", "{{{{{{{{{in}post"))
  end)

  it("matches inner pair when outer one is unclosed", function()
    assert.are.same({
      start = 9,
      ["end"] = 12,
      pre = "pre{body",
      body = "in",
      post = "post",
    }, balanced("{", "}", "pre{body{in}post"))
  end)

  it("ignores extra closing delimiters after the match", function()
    assert.are.same({
      start = 4,
      ["end"] = 7,
      pre = "pre",
      body = "in",
      post = "po}st",
    }, balanced("{", "}", "pre{in}po}st"))
  end)

  it("ignores unmatched closing delimiters before the match", function()
    assert.are.same({
      start = 5,
      ["end"] = 14,
      pre = "pre}",
      body = "in{nest}",
      post = "post",
    }, balanced("{", "}", "pre}{in{nest}}post"))
  end)

  it("returns the first balanced match", function()
    assert.are.same({
      start = 4,
      ["end"] = 9,
      pre = "pre",
      body = "body",
      post = "between{body2}post",
    }, balanced("{", "}", "pre{body}between{body2}post"))
  end)

  it("supports multi-character delimiters", function()
    assert.are.same({
      start = 4,
      ["end"] = 20,
      pre = "pre",
      body = "in<b>nest</b>",
      post = "post",
    }, balanced("<b>", "</b>", "pre<b>in<b>nest</b></b>post"))
  end)

  it("supports multi-character delimiters with unmatched close before match", function()
    assert.are.same({
      start = 8,
      ["end"] = 24,
      pre = "pre</b>",
      body = "in<b>nest</b>",
      post = "post",
    }, balanced("<b>", "</b>", "pre</b><b>in<b>nest</b></b>post"))
  end)

  it("handles overlapping delimiter text 1", function()
    assert.are.same({
      start = 4,
      ["end"] = 10,
      pre = "pre",
      body = "{in}",
      post = "post",
    }, balanced("{{", "}}", "pre{{{in}}}post"))
  end)

  it("handles overlapping delimiter text 2", function()
    assert.are.same({
      start = 4,
      ["end"] = 9,
      pre = "pre",
      body = "in",
      post = "}post",
    }, balanced("{{{", "}}", "pre{{{in}}}post"))
  end)

  it("matches the first valid pair in a mixed string", function()
    assert.are.same({
      start = 5,
      ["end"] = 11,
      pre = "pre{",
      body = "first",
      post = "in{second}post",
    }, balanced("{", "}", "pre{{first}in{second}post"))
  end)

  it("handles empty body", function()
    assert.are.same({
      start = 4,
      ["end"] = 5,
      pre = "pre",
      body = "",
      post = "post",
    }, balanced("<?", "?>", "pre<?>post"))
  end)

  it("handles identical open and close delimiters", function()
    assert.are.same({
      start = 5,
      ["end"] = 12,
      pre = "PRE ",
      body = "BODY",
      post = " POST",
    }, balanced("___", "___", "PRE ___BODY___ POST"))
  end)

  it("returns falsy for invalid or unmatched input", function()
    assert.is_falsy(balanced(nil, nil, "nope"))
    assert.is_falsy(balanced("{", "}", "nope"))
    assert.is_falsy(balanced("{", "}", "{nope"))
    assert.is_falsy(balanced("{", "}", "nope}"))
  end)
end)