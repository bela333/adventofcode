import Control.Monad.Fix (fix)
import Data.Foldable (maximumBy)
import Data.Map (Map, assocs, elems, empty, insertWith, member, update)
import Data.Ord (comparing)
import Debug.Trace (trace, traceShow, traceShowId)

patt = "roygbv"

newtype Counter a = Counter {unCounter :: Map a Int} deriving (Show)

consume :: (Ord a) => a -> Counter a -> Counter a
consume x (Counter m) = Counter $ update (\v -> if v > 1 then Just (v - 1) else Nothing) x m

counterFromList :: (Ord a) => [a] -> Counter a
counterFromList xs = Counter $ foldl' (\m k -> insertWith (+) k 1 m) empty xs

isEmpty :: Counter a -> Bool
isEmpty (Counter m) = null m

counterMember :: (Ord a) => a -> Counter a -> Bool
counterMember x (Counter m) = member x m

next :: Counter Char -> Char -> Char
next available x = head $ filter (flip counterMember available) (x : dropWhile (\x' -> x' /= x) (reverse (patt ++ patt)))

step :: Char -> (String, Int) -> (String, Int)
step target (x : xs, n)
  | target == x = (x : xs, n)
  | otherwise = step target (xs, n + 1)

run :: Char -> (String, Int) -> (String, Int)
run target (x : xs, n) = step target (xs, (n + 1))

main = do
  let field = cycle patt
  instrs <- head . lines <$> readFile "input.txt"
  let counter = counterFromList instrs

  let res =
        fix $
          ( \rec (f, num, available) ->
              if isEmpty available
                then num
                else
                  let nextChar = next available (head f)
                      (f', num') = run nextChar (f, num)
                   in rec (f', num', consume nextChar available)
          )
  print $ res (field, 0, counter)
