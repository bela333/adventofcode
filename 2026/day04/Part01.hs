{-# LANGUAGE PartialTypeSignatures #-}

import Control.Monad (guard)
import Data.List (transpose)
import Data.Maybe (catMaybes)

chunks :: [a] -> Int -> [[a]]
chunks [] _ = []
chunks xs s = (take s xs) : chunks (drop s xs) s

solveBarcode :: String -> Int
solveBarcode barcode = do
  let possibilities :: [_] = do
        l <- [1 .. length barcode]
        let code =
              map ((\xs -> if null xs then "o" else xs) . catMaybes) $
                transpose $
                  chunks (map (\c -> if c == '?' then Nothing else Just c) barcode) l
        let valid = all (\s -> all (== head s) s) code
        guard valid
        return $ l
  head possibilities

main = do
  f <- lines <$> readFile "input.txt"
  let results = map solveBarcode f
  print $ sum results
