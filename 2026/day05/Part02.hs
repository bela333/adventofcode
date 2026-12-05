{-# LANGUAGE PartialTypeSignatures #-}

import Control.Monad (ap, guard, liftM, replicateM)
import Data.STRef (modifySTRef)
import Data.Set (Set, fromList, insert, singleton, size, toList, union)
import Data.Set qualified (map)
import GHC.Internal.STRef (STRef (STRef), newSTRef, readSTRef)
import GHC.ST (ST (ST), runST)

data Instruction = Digit Int | Multiply Int | Divide Int | Replace Char Char | Octal | Backspace
  deriving (Show)

toOctal :: Int -> String
toOctal n = if null v then "0" else v
  where
    v = go n
    go :: Int -> String
    go 0 = []
    go n = go (n `div` 8) ++ (show $ n `mod` 8)

parseInstruction :: String -> Instruction
parseInstruction "oct" = Octal
parseInstruction "bksp" = Backspace
parseInstruction ('*' : x) = Multiply $ read x
parseInstruction ('/' : x) = Divide $ read x
parseInstruction xs
  | elem '-' xs =
      let a = head $ takeWhile (/= '-') xs
          (_ : _ : b) = dropWhile (/= '-') xs
       in Replace a (head b)
parseInstruction xs = Digit $ read xs

simulateInstruction :: String -> Instruction -> String
simulateInstruction "0" (Digit n) = show n
simulateInstruction xs (Digit n) = xs ++ show n
simulateInstruction xs (Multiply n) = show ((read xs) * n)
simulateInstruction xs (Divide n) = show ((read xs) `div` n)
simulateInstruction xs (Replace a b) = map (\x -> if x == a then b else x) xs
simulateInstruction xs Octal = toOctal $ read xs
simulateInstruction (_ : []) Backspace = "0"
simulateInstruction (xs) Backspace = init xs

simulateProgram :: [Instruction] -> String
simulateProgram instrs = foldl' (simulateInstruction) "0" instrs

tests :: [(Integer, String)]
tests =
  [ (1, "[9] [oct] [bksp]"),
    (2, "[9] [/2] [/2]"),
    (4, "[9] [/2]"),
    (5, "[9] [oct] [/2]"),
    (8, "[9] [*9] [bksp]"),
    (9, "[9]"),
    (11, "[9] [oct]"),
    (13, "[9] [oct] [oct]"),
    (36, "[9] [/2] [*9]"),
    (40, "[9] [*9] [/2]"),
    (49, "[9] [9] [/2]"),
    (81, "[9] [*9]"),
    (89, "[9] [*9] [1->9]"),
    (99, "[9] [9]"),
    (119, "[9] [oct] [9]"),
    (121, "[9] [*9] [oct]"),
    (143, "[9] [9] [oct]"),
    (729, "[9] [*9] [*9]"),
    (819, "[9] [*9] [9]"),
    (891, "[9] [9] [*9]"),
    (999, "[9] [9] [9]")
  ]

parseInstructions :: String -> [Instruction]
parseInstructions = map (parseInstruction . init . tail) . words

runTest :: (Integer, String) -> Bool
runTest (target, program) = target == (read $ simulateProgram $ parseInstructions program)

allOptions :: [Instruction] -> String -> Set String
allOptions instrs curr = runST $ do
  foundRef <- newSTRef (singleton curr)
  go foundRef curr
  readSTRef foundRef
  where
    go :: forall a. STRef a (Set String) -> String -> ST a ()
    go foundRef curr = do
      found <- readSTRef foundRef
      let nexts = filter (\xs -> length xs <= 4 && not (xs `elem` found)) $ map (simulateInstruction curr) instrs
      modifySTRef foundRef $ union $ fromList nexts
      mapM (go foundRef) nexts
      return ()

main = do
  instrs <- parseInstructions <$> readFile "input.txt"
  let o = simulateProgram $ parseInstructions $ "[9] [*9] [bksp]"
  putStrLn "Errors in test:"
  print $ filter (not . fst) $ map (\a -> (runTest a, a)) tests

  print $ sum $ map read $ toList $ allOptions instrs "0"
  return ()
