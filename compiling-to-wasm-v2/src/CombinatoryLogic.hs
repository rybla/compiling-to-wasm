{-# LANGUAGE OverloadedStrings #-}
{-# OPTIONS_GHC -Wno-missing-pattern-synonym-signatures #-}
{-# OPTIONS_GHC -Wno-unrecognised-pragmas #-}

{-# HLINT ignore "Use camelCase" #-}

module CombinatoryLogic where

import Control.Category ((>>>))
import LambdaCalculus qualified as Lc
import Text.PrettyPrint.HughesPJClass (Pretty (..), parens, render, text, (<+>))

--------------------------------------------------------------------------------
-- Syntax
--------------------------------------------------------------------------------

data Tm
  = Lf Com
  | Tm :# Tm
  deriving (Show, Eq, Ord)

infixl 4 :#

instance Pretty Tm where
  pPrint (Lf c) = pPrint c
  pPrint (f :# a) = parens $ pPrint f <+> pPrint a

data Com = S | K | I
  deriving (Show, Eq, Ord)

instance Pretty Com where
  pPrint = text . show

--------------------------------------------------------------------------------
-- Semantics
--------------------------------------------------------------------------------

reduce :: Tm -> Maybe Tm
reduce (Lf I :# x) = Just x
reduce (Lf K :# x :# _) = Just x
reduce (Lf S :# x :# y :# z) = Just (x :# z :# (y :# z))
reduce _ = Nothing

normalize :: Tm -> Tm
normalize t = maybe t normalize (go t)
  where
    go :: Tm -> Maybe Tm
    go (Lf _) = Nothing
    go (f :# a) = case go f of
      Just f' -> Just (f' :# a)
      Nothing -> case go a of
        Just a' -> Just (f :# a')
        Nothing -> Nothing

normalize_v2 :: Tm -> Tm
normalize_v2 = \t -> down t [] up1
  where
    -- walk to bottom of spine, then `k t args`
    down t args k = case t of
      f :# a -> down f (a : args) k
      _ -> k t args

    -- try to reduce here
    --   - if reduced, then walk down again
    --   - if not reduced
    --       - if there are some args, then apply to next arg and step up
    --       - if there are no args, then we are at the top, so walk down for last pass
    up1 t args = case reduce t of
      Just t' -> down t' args up1
      Nothing -> case args of
        a : as -> up1 (t :# a) as
        [] -> down t [] up2

    up2 t args = case args of
      [] -> t
      a : as -> up2 (t :# normalize a) as

--------------------------------------------------------------------------------
-- Compile a Lambda Caluclus term to a Cominatory Logic term
--------------------------------------------------------------------------------

data Tm'
  = Var Int
  | Lam Tm'
  | Tm' :@ Tm'
  | Com Com
  deriving (Show, Eq, Ord)

infixl 4 :@

instance Pretty Tm' where
  pPrint (Var x) = pPrint x
  pPrint (Lam b) = "λ" <+> pPrint b
  pPrint (f :@ a) = parens $ pPrint f <+> pPrint a
  pPrint (Com c) = pPrint c

injectLcTm :: Lc.Tm -> Tm'
injectLcTm (Lc.Var x) = Var x
injectLcTm (Lc.Lam b) = Lam (injectLcTm b)
injectLcTm (f Lc.:@ a) = injectLcTm f :@ injectLcTm a

deLam :: Tm' -> Tm'
deLam (Lam b) = case deLam b of
  Var 0 -> Com I
  Var x -> Com K :@ Var x
  Com c -> Com K :@ Com c
  f :@ a -> Com S :@ deLam (Lam f) :@ deLam (Lam a)
  t -> error . render $ "deLam" <+> parens ("Lam" <+> pPrint b) <+> "|" <+> parens ("deLam" <+> pPrint b) <+> "==>" <+> pPrint t
deLam (f :@ a) = deLam f :@ deLam a
deLam t = t

compileTm' :: Tm' -> Tm
compileTm' (Com c) = Lf c
compileTm' (f :@ a) = compileTm' f :# compileTm' a
compileTm' t = error . render $ "compileTm'" <+> pPrint t

compileLcTm :: Lc.Tm -> Tm
compileLcTm = injectLcTm >>> deLam >>> compileTm'
