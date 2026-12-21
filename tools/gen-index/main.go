package main

import (
	"bufio"
	"bytes"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"errors"
	"flag"
	"fmt"
	"io/fs"
	"os"
	"path/filepath"
	"sort"
	"strings"
)

type skill struct {
	Name        string   `json:"name"`
	Description string   `json:"description"`
	Files       []string `json:"files"`
	Digest      string   `json:"digest"`
}

type index struct {
	Skills []skill `json:"skills"`
}

func main() {
	src := flag.String("skills", "skills", "skills directory")
	out := flag.String("out", ".well-known/agent-skills/index.json", "output file")
	flag.Parse()

	if err := run(*src, *out); err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
}

func run(src, out string) error {
	entries, err := os.ReadDir(src)
	if err != nil {
		return err
	}

	var idx index
	for _, e := range entries {
		if !e.IsDir() {
			continue
		}
		s, err := readSkill(filepath.Join(src, e.Name()))
		if err != nil {
			return fmt.Errorf("%s: %w", e.Name(), err)
		}
		if s.Name != e.Name() {
			return fmt.Errorf("%s: name %q does not match folder", e.Name(), s.Name)
		}
		idx.Skills = append(idx.Skills, s)
	}

	data, err := json.MarshalIndent(idx, "", "  ")
	if err != nil {
		return err
	}
	if err := os.MkdirAll(filepath.Dir(out), 0o755); err != nil {
		return err
	}
	return os.WriteFile(out, append(data, '\n'), 0o644)
}

func readSkill(dir string) (skill, error) {
	var s skill
	md, err := os.ReadFile(filepath.Join(dir, "SKILL.md"))
	if err != nil {
		return s, err
	}
	s.Name, s.Description, err = frontmatter(md)
	if err != nil {
		return s, err
	}

	err = filepath.WalkDir(dir, func(path string, d fs.DirEntry, err error) error {
		if err != nil || d.IsDir() {
			return err
		}
		rel, err := filepath.Rel(dir, path)
		if err != nil {
			return err
		}
		s.Files = append(s.Files, filepath.ToSlash(rel))
		return nil
	})
	if err != nil {
		return s, err
	}
	sort.Strings(s.Files)

	h := sha256.New()
	for _, f := range s.Files {
		data, err := os.ReadFile(filepath.Join(dir, f))
		if err != nil {
			return s, err
		}
		fmt.Fprintf(h, "%s\x00%d\x00", f, len(data))
		h.Write(data)
	}
	s.Digest = "sha256:" + hex.EncodeToString(h.Sum(nil))
	return s, nil
}

func frontmatter(md []byte) (name, desc string, err error) {
	sc := bufio.NewScanner(bytes.NewReader(md))
	if !sc.Scan() || strings.TrimSpace(sc.Text()) != "---" {
		return "", "", errors.New("missing frontmatter")
	}
	for sc.Scan() {
		line := sc.Text()
		if strings.TrimSpace(line) == "---" {
			break
		}
		key, val, ok := strings.Cut(line, ":")
		if !ok || strings.HasPrefix(key, " ") {
			continue
		}
		val = strings.Trim(strings.TrimSpace(val), `"'`)
		switch key {
		case "name":
			name = val
		case "description":
			desc = val
		}
	}
	if name == "" || desc == "" {
		return "", "", errors.New("frontmatter needs name and description")
	}
	return name, desc, nil
}
