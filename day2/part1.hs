import System.IO
import Control.Monad
import Data.Maybe (mapMaybe)

colorToValue :: Char -> Maybe Integer
colorToValue a =
  case a of
  'r' -> Just 0
  'o' -> Just 1
  'y' -> Just 2
  'g' -> Just 3
  'b' -> Just 4
  'v' -> Just 5
  _ -> Nothing

step :: Integer -> Integer -> Integer
step progress val = progress + dist
  where
    dist = case (val - progress) `mod` 6 of
      0 -> 6
      n -> n

main :: IO ()
main = do
  let chars = []
  contents <- readFile "input.txt"
  let nums = mapMaybe colorToValue contents
  print (foldl step 0 nums)
