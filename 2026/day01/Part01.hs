import Data.List (sortOn)
import Data.Map (empty, insertWith, toList)

main :: IO ()
main = do
  content <- readFile "input.txt"
  let ids :: [Int] = map read $ lines content
  let counts = foldl' (\m id -> insertWith (+) id (1 :: Int) m) empty ids
  let sorted = map fst $ sortOn (negate . snd) (toList counts)
  print $ foldl' (*) 1 $ take 3 sorted
  print $ foldl' (*) 1 $ take 3 $ reverse sorted
