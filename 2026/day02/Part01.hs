step :: Char -> (String, Int) -> (String, Int)
step target (x : xs, n)
  | target == x = (x : xs, n)
  | otherwise = step target (xs, n + 1)

run :: Char -> (String, Int) -> (String, Int)
run target (x : xs, n) = step target (xs, (n + 1))

main = do
  let field = cycle "roygbv"
  instrs <- head . lines <$> readFile "input.txt"
  -- let counter = 0
  print $ snd $ foldl' (flip run) (field, 0) instrs
