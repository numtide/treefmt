package test_test

import (
	"io/fs"
	"path/filepath"
	"strings"
	"testing"
	"unicode"
	"unicode/utf8"

	"github.com/stretchr/testify/require"
)

func moduleFileNameOK(r rune) bool {
	if r >= utf8.RuneSelf {
		return unicode.IsLetter(r)
	}

	return '0' <= r && r <= '9' || 'A' <= r && r <= 'Z' || 'a' <= r && r <= 'z' ||
		strings.ContainsRune("!#$%&()+,-.=@[]^_{}~ ", r)
}

func TestExamplesFileNamesUseCharactersGoGetAllows(t *testing.T) {
	err := filepath.WalkDir("examples", func(path string, entry fs.DirEntry, err error) error {
		if err != nil {
			return err
		}

		for _, r := range entry.Name() {
			if !moduleFileNameOK(r) {
				t.Errorf("%q contains %q, which go get rejects in file names; write it in writeExamplesThatGoGetRejects", path, r)

				break
			}
		}

		return nil
	})
	require.NoError(t, err)
}
