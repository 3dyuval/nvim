// drill: debugger basics on leetcode-style solutions
// subject: breakpoint, continue, step over / into / out, REPL, quit
// augment: <leader>dc both starts the program and resumes it. The highlighted
//   line has NOT run yet. Remove old breakpoints before the next section.
//
// - [ ] TODO: §1 on the `const need` line <leader>dd, then <leader>dc → (should freeze on that line with the debug panels open)
// - [ ] TODO: §1 <leader>dc again → (should freeze on the same line, one loop later)
// - [ ] TODO: §1 <leader>dq, then <leader>dd on the same line → (should stop the program and remove the breakpoint)
// - [ ] TODO: §2 on the `let total` line <leader>dd, <leader>dc, then <leader>do repeatedly → (should move one line at a time and show total growing)
// - [ ] TODO: §3 on the `const clean` line <leader>dd, <leader>dc, then <leader>di → (should jump inside normalize)
// - [ ] TODO: §3 while inside normalize <leader>du → (should come back out to isPalindrome)
// - [ ] TODO: §4 on the `if (sum` line <leader>dd, <leader>dc, then <leader>dr and type: numbers[lo] + numbers[hi] → (should print the value at this moment)
// - [ ] TODO: §5 on the `best =` line <leader>dd, <leader>dc, watch left and right on each <leader>dc → (should reveal when left moves the wrong way)
// - [ ] TODO: §5 <leader>dq, fix the bug, save, <leader>dl → (should run again and end with 2)

// §1
function twoSum(nums: number[], target: number): number[] {
  const seen = new Map<number, number>()
  for (let i = 0; i < nums.length; i++) {
    const need = target - nums[i]
    if (seen.has(need)) return [seen.get(need)!, i]
    seen.set(nums[i], i)
  }
  return []
}


// §2
function runningSum(nums: number[]): number[] {
  let total = 0
  const out: number[] = []
  for (const n of nums) {
    total += n
    out.push(total)
  }
  return out
}


// §3
function normalize(s: string): string {
  const lower = s.toLowerCase()
  return lower.replace(/[^a-z0-9]/g, '')
}

function isPalindrome(s: string): boolean {
  const clean = normalize(s)
  const reversed = [...clean].reverse().join('')
  return clean === reversed
}


// §4
function twoSumSorted(numbers: number[], target: number): number[] {
  let lo = 0
  let hi = numbers.length - 1
  while (lo < hi) {
    const sum = numbers[lo] + numbers[hi]
    if (sum === target) return [lo + 1, hi + 1]
    if (sum < target) lo++
    else hi--
  }
  return []
}


// §5
function lengthOfLongestSubstring(s: string): number {
  const last = new Map<string, number>()
  let left = 0
  let best = 0
  for (let right = 0; right < s.length; right++) {
    const c = s[right]
    if (last.has(c)) left = last.get(c)! + 1
    last.set(c, right)
    best = Math.max(best, right - left + 1)
  }
  return best
}


console.log('§1', twoSum([3, 8, 2, 7], 9))
console.log('§2', runningSum([1, 2, 3, 4]))
console.log('§3', isPalindrome('Never odd or even'))
console.log('§4', twoSumSorted([1, 3, 4, 6, 10], 10))
console.log('§5', lengthOfLongestSubstring('abba'), 'expected 2')
