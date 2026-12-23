// RUN: heir-opt --openfhe-configure-crypto-context --split-input-file %s | FileCheck %s

// Test whether detection works for one main function

!ct = !openfhe.ciphertext

func.func @simple_sum(%arg0: !openfhe.crypto_context, %arg1: !ct) -> !ct {
  %14 = openfhe.mod_reduce %arg0, %arg1 : (!openfhe.crypto_context, !ct) -> !ct
  return %14 : !ct
}

// CHECK: @simple_sum
// CHECK: @simple_sum__generate_crypto_context
// CHECK: @simple_sum__configure_crypto_context

// -----

// Test whether called function is skipped

!ct = !openfhe.ciphertext

func.func @test(%arg0: !openfhe.crypto_context, %arg1: !ct) -> !ct {
  return %arg1 : !ct
}

func.func @simple_sum(%arg0: !openfhe.crypto_context, %arg1: !ct) -> !ct {
  %0 = openfhe.mod_reduce %arg0, %arg1 : (!openfhe.crypto_context, !ct) -> !ct
  %1 = call @test(%arg0, %0) : (!openfhe.crypto_context, !ct) -> !ct
  return %1 : !ct
}

// CHECK: @test
// CHECK: @simple_sum
// CHECK: @simple_sum__generate_crypto_context
// CHECK: @simple_sum__configure_crypto_context

// -----

// Test whether an entry function whose name contains "__" is detected by its
// interface role, and generated helpers are still skipped

!ct = !openfhe.ciphertext

func.func @__foo__encrypt__arg0(%arg0: !openfhe.crypto_context, %arg1: !ct) -> !ct attributes {heir.interface = {func_name = "__foo", index = 0 : i64, roles = ["client.encrypt"]}} {
  return %arg1 : !ct
}

func.func @__foo(%arg0: !openfhe.crypto_context, %arg1: !ct) -> !ct attributes {heir.interface = {func_name = "__foo", roles = ["entry", "server.evaluate"]}} {
  %0 = openfhe.mod_reduce %arg0, %arg1 : (!openfhe.crypto_context, !ct) -> !ct
  return %0 : !ct
}

// CHECK: @__foo__encrypt__arg0
// CHECK: @__foo(
// CHECK-NOT: @__foo__encrypt__arg0__
// CHECK: @__foo__generate_crypto_context
// CHECK: @__foo__configure_crypto_context
