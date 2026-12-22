// RUN: heir-opt --inline-activations --split-input-file --verify-diagnostics %s

// A public entry function named "relu" is rejected with a clear error.
// expected-error@below {{public function 'relu' has the same name as an activation function}}
func.func @relu(%arg0: tensor<8xf32>) -> tensor<8xf32> {
  return %arg0 : tensor<8xf32>
}

// -----

// The numbered form "relu_<digits>" is rejected too.
// expected-error@below {{public function 'relu_2' has the same name as an activation function}}
func.func @relu_2(%arg0: tensor<8xf32>) -> tensor<8xf32> {
  return %arg0 : tensor<8xf32>
}

// -----

// Names that only start with "relu" are fine.
func.func @relu_not(%arg0: tensor<8xf32>) -> tensor<8xf32> {
  return %arg0 : tensor<8xf32>
}
