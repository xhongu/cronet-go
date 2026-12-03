//go:build with_purego

package cronet

import "github.com/xhongu/cronet-go/internal/cronet"

func checkLibrary() error {
	return cronet.LoadLibrary("")
}
