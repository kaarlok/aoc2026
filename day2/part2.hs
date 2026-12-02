import System.IO
import Control.Monad
import Data.Maybe (mapMaybe)
import Data.Map (Map, alter, fromList, empty, keys)
import Data.List (maximumBy)
import Data.Ord (comparing)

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

buildOccurences :: Map Integer Integer -> Integer -> Map Integer Integer
buildOccurences m c =
  alter (\x -> case x of 
    Nothing -> Just 1;
    Just n -> Just (n+1)
  ) c m

dist :: Integer -> Integer -> Integer
dist progress val =
  case (val - progress) `mod` 6 of
      0 -> 6
      n -> n

-- solution, written recursively
-- Arguments: occurrence map, current progress, returns answer
solution :: Map Integer Integer -> Integer -> Integer
solution m p = 
  if m == empty then p else
  let key = maximumBy (comparing (dist p)) (keys m) 
  in solution (alter (\x -> case x of
       Just n | n>1 -> Just (n-1)
       _ -> Nothing;
     ) key m) (p+dist p key)

main :: IO ()
main = do
  contents <- readFile "input.txt"
  let nums = mapMaybe colorToValue contents
  let map = foldl buildOccurences empty nums
  print (solution map 0)
