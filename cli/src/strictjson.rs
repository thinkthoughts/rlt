//! RLT-AGENT-001: a strict, dependency-free JSON reader and canonical writer
//! for the `rlt-claim/1` / `rlt-audit/1` interface. Outside the trusted base:
//! it decides only whether a request is well-formed data.
//!
//! Accepted language: RFC 8259 JSON text with these additional refusals —
//! duplicate object keys, numbers other than integers representable as i64,
//! nesting deeper than `MAX_DEPTH`, lone surrogate escapes, a byte-order mark,
//! and any trailing non-whitespace. Objects are stored sorted by key
//! (`BTreeMap`), so the canonical serialization is key-sorted by construction.

use std::collections::BTreeMap;
use std::fmt::Write as _;

pub const MAX_DEPTH: usize = 64;

#[derive(Clone, Debug, PartialEq, Eq)]
pub enum Value {
    Null,
    Bool(bool),
    Int(i64),
    Str(String),
    Arr(Vec<Value>),
    Obj(BTreeMap<String, Value>),
}

impl Value {
    pub fn s(v: impl Into<String>) -> Value {
        Value::Str(v.into())
    }
    pub fn strs<S: AsRef<str>>(v: &[S]) -> Value {
        Value::Arr(v.iter().map(|x| Value::s(x.as_ref())).collect())
    }
    pub fn opt(v: Option<impl Into<String>>) -> Value {
        v.map(|x| Value::s(x)).unwrap_or(Value::Null)
    }
    pub fn as_str(&self) -> Option<&str> {
        match self {
            Value::Str(s) => Some(s),
            _ => None,
        }
    }
    pub fn as_obj(&self) -> Option<&BTreeMap<String, Value>> {
        match self {
            Value::Obj(o) => Some(o),
            _ => None,
        }
    }
    pub fn get(&self, k: &str) -> Option<&Value> {
        self.as_obj().and_then(|o| o.get(k))
    }
}

/// Build an object from `(key, value)` pairs. A repeated key is a programming
/// error in the caller and panics (outputs are constructed, never parsed).
pub fn obj(fields: Vec<(&str, Value)>) -> Value {
    let mut m = BTreeMap::new();
    for (k, v) in fields {
        assert!(
            m.insert(k.to_string(), v).is_none(),
            "duplicate output key {k}"
        );
    }
    Value::Obj(m)
}

struct P<'a> {
    b: &'a [u8],
    i: usize,
}

fn err<T>(i: usize, msg: &str) -> Result<T, String> {
    Err(format!("JSON byte {i}: {msg}"))
}

impl P<'_> {
    fn ws(&mut self) {
        while let Some(c) = self.b.get(self.i) {
            if matches!(c, b' ' | b'\t' | b'\n' | b'\r') {
                self.i += 1;
            } else {
                break;
            }
        }
    }
    fn lit(&mut self, w: &str, v: Value) -> Result<Value, String> {
        if self.b[self.i..].starts_with(w.as_bytes()) {
            self.i += w.len();
            Ok(v)
        } else {
            err(self.i, "invalid literal")
        }
    }
    fn value(&mut self, depth: usize) -> Result<Value, String> {
        if depth > MAX_DEPTH {
            return err(self.i, "nesting exceeds the depth limit");
        }
        self.ws();
        match self.b.get(self.i) {
            None => err(self.i, "unexpected end of input"),
            Some(b'n') => self.lit("null", Value::Null),
            Some(b't') => self.lit("true", Value::Bool(true)),
            Some(b'f') => self.lit("false", Value::Bool(false)),
            Some(b'"') => self.string().map(Value::Str),
            Some(b'[') => {
                self.i += 1;
                let mut a = Vec::new();
                self.ws();
                if self.b.get(self.i) == Some(&b']') {
                    self.i += 1;
                    return Ok(Value::Arr(a));
                }
                loop {
                    a.push(self.value(depth + 1)?);
                    self.ws();
                    match self.b.get(self.i) {
                        Some(b',') => self.i += 1,
                        Some(b']') => {
                            self.i += 1;
                            return Ok(Value::Arr(a));
                        }
                        _ => return err(self.i, "expected `,` or `]`"),
                    }
                }
            }
            Some(b'{') => {
                self.i += 1;
                let mut m = BTreeMap::new();
                self.ws();
                if self.b.get(self.i) == Some(&b'}') {
                    self.i += 1;
                    return Ok(Value::Obj(m));
                }
                loop {
                    self.ws();
                    if self.b.get(self.i) != Some(&b'"') {
                        return err(self.i, "expected an object key string");
                    }
                    let at = self.i;
                    let k = self.string()?;
                    self.ws();
                    if self.b.get(self.i) != Some(&b':') {
                        return err(self.i, "expected `:`");
                    }
                    self.i += 1;
                    let v = self.value(depth + 1)?;
                    if m.contains_key(&k) {
                        return err(at, &format!("duplicate key {k:?}"));
                    }
                    m.insert(k, v);
                    self.ws();
                    match self.b.get(self.i) {
                        Some(b',') => self.i += 1,
                        Some(b'}') => {
                            self.i += 1;
                            return Ok(Value::Obj(m));
                        }
                        _ => return err(self.i, "expected `,` or `}`"),
                    }
                }
            }
            Some(b'-' | b'0'..=b'9') => self.number(),
            Some(_) => err(self.i, "unexpected character"),
        }
    }
    fn number(&mut self) -> Result<Value, String> {
        let start = self.i;
        if self.b.get(self.i) == Some(&b'-') {
            self.i += 1;
        }
        let digits = self.i;
        while matches!(self.b.get(self.i), Some(b'0'..=b'9')) {
            self.i += 1;
        }
        if self.i == digits {
            return err(start, "invalid number");
        }
        if self.b[digits] == b'0' && self.i - digits > 1 {
            return err(start, "leading zero");
        }
        if matches!(self.b.get(self.i), Some(b'.' | b'e' | b'E')) {
            return err(start, "only integers are accepted");
        }
        let s = std::str::from_utf8(&self.b[start..self.i]).unwrap();
        s.parse::<i64>()
            .map(Value::Int)
            .or_else(|_| err(start, "integer out of range"))
    }
    fn hex4(&mut self) -> Result<u32, String> {
        let h = self
            .b
            .get(self.i..self.i + 4)
            .and_then(|h| std::str::from_utf8(h).ok())
            .and_then(|h| u32::from_str_radix(h, 16).ok())
            .ok_or(format!("JSON byte {}: invalid \\u escape", self.i))?;
        self.i += 4;
        Ok(h)
    }
    fn string(&mut self) -> Result<String, String> {
        self.i += 1; // opening quote
        let mut out = String::new();
        loop {
            let Some(&c) = self.b.get(self.i) else {
                return err(self.i, "unterminated string");
            };
            match c {
                b'"' => {
                    self.i += 1;
                    return Ok(out);
                }
                b'\\' => {
                    self.i += 1;
                    let Some(&e) = self.b.get(self.i) else {
                        return err(self.i, "unterminated escape");
                    };
                    self.i += 1;
                    match e {
                        b'"' => out.push('"'),
                        b'\\' => out.push('\\'),
                        b'/' => out.push('/'),
                        b'b' => out.push('\u{08}'),
                        b'f' => out.push('\u{0C}'),
                        b'n' => out.push('\n'),
                        b'r' => out.push('\r'),
                        b't' => out.push('\t'),
                        b'u' => {
                            let at = self.i;
                            let hi = self.hex4()?;
                            let cp = if (0xD800..0xDC00).contains(&hi) {
                                if self.b.get(self.i..self.i + 2) != Some(b"\\u") {
                                    return err(at, "lone surrogate");
                                }
                                self.i += 2;
                                let lo = self.hex4()?;
                                if !(0xDC00..0xE000).contains(&lo) {
                                    return err(at, "lone surrogate");
                                }
                                0x10000 + ((hi - 0xD800) << 10) + (lo - 0xDC00)
                            } else if (0xDC00..0xE000).contains(&hi) {
                                return err(at, "lone surrogate");
                            } else {
                                hi
                            };
                            out.push(char::from_u32(cp).ok_or("invalid code point")?);
                        }
                        _ => return err(self.i - 1, "invalid escape"),
                    }
                }
                0x00..=0x1F => return err(self.i, "unescaped control character in string"),
                _ => {
                    // Copy one UTF-8 scalar (the input was validated as UTF-8).
                    let len = match c {
                        0x00..=0x7F => 1,
                        0xC0..=0xDF => 2,
                        0xE0..=0xEF => 3,
                        _ => 4,
                    };
                    out.push_str(std::str::from_utf8(&self.b[self.i..self.i + len]).unwrap());
                    self.i += len;
                }
            }
        }
    }
}

/// Parse one JSON text under the strict rules above.
pub fn parse(bytes: &[u8]) -> Result<Value, String> {
    if std::str::from_utf8(bytes).is_err() {
        return Err("the request is not UTF-8".into());
    }
    if bytes.starts_with(&[0xEF, 0xBB, 0xBF]) {
        return Err("a byte-order mark is not accepted".into());
    }
    let mut p = P { b: bytes, i: 0 };
    let v = p.value(0)?;
    p.ws();
    if p.i != bytes.len() {
        return err(p.i, "trailing content after the JSON value");
    }
    Ok(v)
}

/// Canonical compact serialization: keys sorted (by construction), no
/// insignificant whitespace, strings escaped as `explain::json_string`.
pub fn canonical(v: &Value) -> String {
    let mut s = String::new();
    write_value(v, None, 0, &mut s);
    s
}

/// The same value, indented by two spaces, with a final newline.
pub fn pretty(v: &Value) -> String {
    let mut s = String::new();
    write_value(v, Some(2), 0, &mut s);
    s.push('\n');
    s
}

fn write_value(v: &Value, ind: Option<usize>, level: usize, out: &mut String) {
    let nl = |out: &mut String, l: usize| {
        if let Some(n) = ind {
            out.push('\n');
            out.push_str(&" ".repeat(n * l));
        }
    };
    match v {
        Value::Null => out.push_str("null"),
        Value::Bool(b) => out.push_str(if *b { "true" } else { "false" }),
        Value::Int(i) => {
            let _ = write!(out, "{i}");
        }
        Value::Str(s) => crate::explain::json_string(s, out),
        Value::Arr(a) if a.is_empty() => out.push_str("[]"),
        Value::Obj(o) if o.is_empty() => out.push_str("{}"),
        Value::Arr(a) => {
            out.push('[');
            for (i, x) in a.iter().enumerate() {
                if i > 0 {
                    out.push(',');
                }
                nl(out, level + 1);
                write_value(x, ind, level + 1, out);
            }
            nl(out, level);
            out.push(']');
        }
        Value::Obj(o) => {
            out.push('{');
            for (i, (k, x)) in o.iter().enumerate() {
                if i > 0 {
                    out.push(',');
                }
                nl(out, level + 1);
                crate::explain::json_string(k, out);
                out.push(':');
                if ind.is_some() {
                    out.push(' ');
                }
                write_value(x, ind, level + 1, out);
            }
            nl(out, level);
            out.push('}');
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn strictness() {
        assert!(parse(br#"{"a":1,"a":2}"#)
            .unwrap_err()
            .contains("duplicate"));
        assert!(parse(b"1.5").is_err());
        assert!(parse(b"1e3").is_err());
        assert!(parse(b"01").is_err());
        assert!(parse(b"{} x").is_err());
        assert!(parse(b"{a: 1}").is_err());
        assert!(parse(br#""\ud800""#).is_err());
        assert!(parse(b"\xEF\xBB\xBF{}").is_err());
        assert!(parse(b"\"a\x01\"").is_err());
        assert!(parse(&[b'['; 100]).is_err());
        assert!(parse(b"[1,]").is_err());
        assert!(parse(b"99999999999999999999").is_err());
        assert_eq!(
            parse(br#""\ud83d\ude00 \u00e9""#).unwrap(),
            Value::s("\u{1F600} \u{e9}")
        );
    }

    #[test]
    fn canonical_is_sorted_and_stable() {
        let v = parse(br#"{ "b": [1, {"z": null, "a": true}], "a": "x" }"#).unwrap();
        assert_eq!(canonical(&v), r#"{"a":"x","b":[1,{"a":true,"z":null}]}"#);
        assert_eq!(parse(canonical(&v).as_bytes()).unwrap(), v);
        assert_eq!(parse(pretty(&v).as_bytes()).unwrap(), v);
    }
}
