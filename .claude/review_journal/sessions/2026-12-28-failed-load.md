# Unit 11, failed threaded scene loads

Picked Boot's failure branch because it drops an accepted load request on
the way to the default level. In a standalone 4.7.1 headless SceneTree a
missing user:// scene returned OK from load_threaded_request and reached
THREAD_LOAD_FAILED (2). Quitting then leaked a RefCounted. Calling
load_threaded_get left status INVALID_RESOURCE (0) and no leak.

c04a81a collects only THREAD_LOAD_FAILED before Boot._load_failed clears
the path. Invalid paths, pack failures and synchronous loads are unchanged.
The regression exercises Boot._process with a real failed request and
captures the default scene request. Before the fix fallback worked but
the status stayed 2 and one object leaked. Afterwards all 75 shell menu
tests passed with no ObjectDB warning. The known headless RID errors
also appeared. Focused verification only per the remaining allowance.
