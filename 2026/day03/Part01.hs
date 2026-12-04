{-# LANGUAGE PartialTypeSignatures #-}

import Control.Monad (guard)
import Data.Set (fromList, member)

main = do
  f <- lines <$> readFile "input.txt"
  let height = length f
      width = length $ head f
  let trees :: [(Int, Int)] = map snd $ filter ((== '#') . fst) $ concat $ map (\(line, y) -> map (\(c, x) -> (c, (x, y))) (zip line [0 ..])) (zip f [0 ..])
  let treeset = fromList trees
  let squares :: [_] = do
        y <- [0 .. height - 2]
        let treesiny = filter ((== y) . snd) trees
        tree1 <- treesiny
        tree2 <- treesiny
        guard $ (fst tree1) < (fst tree2)
        let dist = fst tree2 - fst tree1
        let tree3 = (fst tree1, dist + snd tree1)
        let tree4 = (fst tree2, dist + snd tree2)
        guard $ member tree3 treeset
        guard $ member tree4 treeset
        return (tree1, dist)

  print $ length squares
  return ()
