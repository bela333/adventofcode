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
        tree1 <- trees
        tree2 <- trees
        guard $ tree1 /= tree2
        guard $ fst tree1 < fst tree2
        guard $ snd tree1 <= snd tree2
        let vec = (fst tree2 - fst tree1, snd tree2 - snd tree1)
        let normal = (-snd vec, fst vec)
        let tree3 = (fst tree1 + fst normal, snd tree1 + snd normal)
        let tree4 = (fst tree2 + fst normal, snd tree2 + snd normal)
        guard $ fst tree3 >= 0 && fst tree3 < width && snd tree3 >= 0 && snd tree3 < height
        guard $ fst tree4 >= 0 && fst tree4 < width && snd tree4 >= 0 && snd tree4 < height
        guard $ member tree3 treeset
        guard $ member tree4 treeset
        return $ (tree1, tree2, tree3, tree4)

  print $ length $ squares
  return ()
