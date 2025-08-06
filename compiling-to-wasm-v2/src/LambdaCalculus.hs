{-# LANGUAGE OverloadedStrings #-}
{-# OPTIONS_GHC -Wno-missing-export-lists #-}

module LambdaCalculus where

import Text.PrettyPrint.HughesPJClass (Pretty (..), parens, (<+>))

data Tm
  = Var Int
  | Lam Tm
  | Tm :@ Tm
  deriving (Show, Eq, Ord)

infixl 4 :@

instance Pretty Tm where
  pPrint (Var x) = pPrint x
  pPrint (Lam b) = "λ" <+> pPrint b
  pPrint (f :@ a) = parens $ pPrint f <+> pPrint a
