//! Release notes, written in Markdown, as the plain text the dialog shows.

pub fn plain_notes(markdown: &str) -> String {
    let mut text = String::new();
    let mut rest = markdown;
    while let Some((before, comment)) = rest.split_once("<!--") {
        text.push_str(before);
        rest = comment.split_once("-->").map_or("", |(_, after)| after);
    }
    text.push_str(rest);

    let mut lines: Vec<String> = Vec::new();
    for line in text.lines() {
        let line = line.trim_end();
        if line.trim_start().starts_with('|') {
            continue;
        }
        let heading = line.trim_start().trim_start_matches('#');
        let line = if heading.len() < line.trim_start().len() && heading.starts_with(' ') {
            heading.trim_start()
        } else {
            line
        };
        let line = without_links(&line.replace("**", "").replace('`', ""));
        // One empty line at most, and none at the start.
        if !line.is_empty() || lines.last().is_some_and(|last| !last.is_empty()) {
            lines.push(line);
        }
    }
    lines.join("\n").trim_end().to_string()
}

/// `[text](url)` and `![text](url)` as `text`.
fn without_links(line: &str) -> String {
    let mut out = String::new();
    let mut rest = line;
    while let Some(middle) = rest.find("](") {
        let (before, after) = (&rest[..middle], &rest[middle + 2..]);
        let (Some(open), Some(close)) = (before.rfind('['), after.find(')')) else {
            out.push_str(&rest[..middle + 2]);
            rest = after;
            continue;
        };
        let head = &before[..open];
        out.push_str(head.strip_suffix('!').unwrap_or(head));
        out.push_str(&before[open + 1..]);
        rest = &after[close + 1..];
    }
    out.push_str(rest);
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn markdown_reads_as_plain_text() {
        let notes = "<!-- hidden\nlines -->\n## **New**\n\n\n- `Fix` the [window](https://x.test/a)\n  - ![icon](a.png) nested\n\n| a | b |\n|---|---|\n| 1 | 2 |\n\n#1 stays, [not a link] too\n<!-- open";
        assert_eq!(
            plain_notes(notes),
            "New\n\n- Fix the window\n  - icon nested\n\n#1 stays, [not a link] too"
        );
        assert_eq!(plain_notes(""), "");
    }
}
