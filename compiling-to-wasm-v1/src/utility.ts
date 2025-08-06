export function do_<A>(k: () => A): A {
  return k();
}

export function fromNever<A>(x: never): A {
  return x;
}
