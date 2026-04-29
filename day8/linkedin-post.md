# Day 8 LinkedIn Post

---

Day 8 of the 30-Day Terraform Challenge.

Today's concept was one of those that changes how you think about writing infrastructure code permanently.

I spent the first seven days building things that worked. Today I learned how to build things that *scale* — not in the cloud sense, but in the engineering sense. Code you can reuse, share with a team, and change in one place instead of ten.

The exercise was straightforward: take infrastructure I had been building all week and package it properly. Define what goes in. Define what comes out. Make sure nothing is hardcoded. The result is a component that can be deployed to any environment with a few lines of configuration — no copy-pasting, no drift between environments, no "I changed it in dev but forgot production."

The debugging was where I actually learned. Hit three separate errors getting this running. The one that stuck with me was a 502 I spent time chasing before realising the problem was a single line — a network rule that was too permissive. The fix was four words. Understanding *why* it was wrong was the real takeaway.

I am behind on the challenge. The deadline passed. But I am still here, writing code, shipping infrastructure, and documenting it properly. I have decided that finishing this correctly matters more than finishing it on time.

If you are in the middle of something you almost stopped — keep going.

---

#30DayTerraformChallenge #TerraformChallenge #Terraform #IaC #DevOps #AWSUserGroupKenya #EveOps
