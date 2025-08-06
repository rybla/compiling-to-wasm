import B from "binaryen";
import type { Mod } from "./ontology";
import { fromNever } from "./utility";

export default async function compile(mod: Mod): Promise<B.Module> {
  const bmod = new B.Module();

  let termDefs_counter: number = 0;

  const termDefs_tableName = "termDefs";

  for (const decl of mod.decls) {
    if (decl.type === "TermDef") {
      bmod.addFunction(
        decl.name,
        B.createType([]), // TODO
        B.createType([]), // TODO
        [],
        bmod.block(null, [
          // TODO
        ]),
      );
    } else {
      return fromNever(decl.type);
    }
  }

  const termDefs_tableRef = bmod.addTable(
    termDefs_tableName,
    termDefs_counter,
    B.funcref,
  );

  return bmod;
}
