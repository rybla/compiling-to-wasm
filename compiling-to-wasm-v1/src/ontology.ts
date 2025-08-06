export type Mod = {
  decls: Decl[];
};

export type Decl = {
  type: "TermDef";
  name: string;
  value: Expr;
};

export type Expr = Var | Lam | App | Const;
export type Var = { type: "var"; name: string };
export type Lam = { type: "lam"; name: string; body: Expr };
export type App = { type: "app"; fun: Expr; arg: Expr };
export type Const = { type: "const"; valueType: "i32"; value: number };
