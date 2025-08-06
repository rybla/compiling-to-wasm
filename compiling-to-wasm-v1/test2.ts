import B from "binaryen";
import * as fs from "fs/promises";

async function main() {
  const mod = new B.Module();

  mod.addTable("fns", 2, B.funcref);

  mod.addFunction(
    "add",
    B.createType([B.i32, B.i32]),
    B.i32,
    [B.i32],
    mod.block(null, [
      mod.local.set(
        2,
        mod.i32.add(mod.local.get(0, B.i32), mod.local.get(1, B.i32)),
      ),
      mod.return(mod.local.get(2, B.i32)),
    ]),
  );
  mod.addFunctionExport("add", "add");

  // optimize
  mod.optimize();

  // validate
  if (!mod.validate()) throw new Error("validation error");

  // write text and binary formats
  fs.writeFile("output/test1.wat", mod.emitText(), "utf8");
  const wasm = mod.emitBinary();
  fs.writeFile("output/test1.wasm", wasm, "base64");

  // instantiate
  const compiled = new WebAssembly.Module(wasm);
  const instance = new WebAssembly.Instance(compiled, {});
  const add = instance.exports.add;
  if (add === undefined) throw new Error("export not found: `add`");
  if (typeof add !== "function")
    throw new Error("export is not a functon: `add`");
  console.log(`add(1, 2) ==> ${add(1, 2)}`);
}

await main();
